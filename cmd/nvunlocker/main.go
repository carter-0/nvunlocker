package main

import (
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"nvunlocker/internal/catalog"
	"nvunlocker/internal/core"
	"os"
	"strings"
	"time"
)

func main() { os.Exit(run(os.Args[1:], os.Stdout, os.Stderr, core.Discover)) }

type discoverer func(context.Context) ([]core.Device, error)

func run(args []string, out, errOut io.Writer, discover discoverer) int {
	fail := func(err error) int { fmt.Fprintln(errOut, "nvunlocker:", err); return 1 }
	if len(args) == 0 || args[0] == "help" || args[0] == "--help" {
		fmt.Fprintln(out, `nvunlocker — NVIDIA research inventory and compatibility planner

Commands:
  devices                         Read NVIDIA GPU inventory
  features                        List feature identifiers
  matrix                          Show embedded research observations
  apply [flags]                   Plan one session (execution unavailable)
  install [flags]                 Plan persistence (installation unavailable)

Shared apply/install flags:
  --gpu UUID|PCI_BUS_ID|INDEX      Required with multiple detected GPUs
  --features ID,ID                Omit to evaluate every known feature
  --dry-run                       Return the plan without requesting execution
  --json                          Machine-readable output

Examples:
  nvunlocker apply --dry-run
  nvunlocker apply --gpu GPU-... --features tensor-fp32 --dry-run
  nvunlocker install --gpu GPU-... --dry-run --json

This draft never changes GPU state, installs services, or requests root.`)
		return 0
	}
	command := args[0]
	if command != "devices" && command != "features" && command != "matrix" && command != "apply" && command != "install" {
		return fail(fmt.Errorf("unknown command %q; see help", command))
	}
	fs := flag.NewFlagSet(command, flag.ContinueOnError)
	fs.SetOutput(errOut)
	jsonOutput := fs.Bool("json", false, "JSON output")
	var gpu, features string
	var dryRun bool
	if command == "apply" || command == "install" {
		fs.StringVar(&gpu, "gpu", "", "GPU UUID, PCI bus ID, or inventory index")
		fs.StringVar(&features, "features", "", "comma-separated feature identifiers")
		fs.BoolVar(&dryRun, "dry-run", false, "plan only")
	}
	if err := fs.Parse(args[1:]); err != nil {
		if err == flag.ErrHelp {
			return 0
		}
		return 1
	}
	if fs.NArg() != 0 {
		return fail(fmt.Errorf("unexpected positional arguments: %v", fs.Args()))
	}
	m, err := catalog.Load()
	if err != nil {
		return fail(err)
	}
	emit := func(v any) int {
		enc := json.NewEncoder(out)
		enc.SetIndent("", "  ")
		if err := enc.Encode(v); err != nil {
			return fail(err)
		}
		return 0
	}
	if command == "matrix" {
		return emit(m)
	}
	if command == "features" {
		if *jsonOutput {
			return emit(m.Features)
		}
		for _, f := range m.Features {
			fmt.Fprintf(out, "%-24s %s\n", f.ID, f.Description)
		}
		return 0
	}
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	devices, err := discover(ctx)
	if err != nil {
		return fail(err)
	}
	if command == "devices" {
		if *jsonOutput {
			return emit(devices)
		}
		if len(devices) == 0 {
			fmt.Fprintln(out, "No NVIDIA GPUs detected.")
		}
		for _, d := range devices {
			fmt.Fprintf(out, "%s  %s  %s  %s  driver=%s  PCI=10de:%s  VRAM=%s MiB\n", d.Index, d.UUID, d.BDF, d.Name, d.Driver, d.DeviceID, d.MemoryMiB)
		}
		return 0
	}
	d, err := core.Select(devices, gpu)
	if err != nil {
		return fail(err)
	}
	var requested []string
	if features != "" {
		for _, id := range strings.Split(features, ",") {
			id = strings.TrimSpace(id)
			if id == "" {
				return fail(fmt.Errorf("empty feature identifier"))
			}
			requested = append(requested, id)
		}
	}
	p, err := core.BuildPlan(m, d, requested, command)
	if err != nil {
		return fail(err)
	}
	if *jsonOutput {
		if code := emit(p); code != 0 {
			return code
		}
	} else {
		fmt.Fprintf(out, "PLAN ONLY — %s\nGPU: %s (%s), driver %s\nSelection: %s\n", command, d.Name, d.UUID, d.Driver, p.Selection)
		for _, decision := range p.Decisions {
			fmt.Fprintf(out, "%-24s %-12s %s\n", decision.Feature, decision.Compatibility, decision.Reason)
		}
		fmt.Fprintln(out, "Blocked:", p.Blocker)
	}
	if !dryRun {
		fmt.Fprintln(errOut, "Execution unavailable: no changes made. Use --dry-run to inspect a plan.")
		return 2
	}
	return 0
}
