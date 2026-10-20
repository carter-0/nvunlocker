// Package core contains read-only inventory and compatibility planning.
package core

import (
	"context"
	"encoding/csv"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os/exec"
	"regexp"
	"strings"
)

type Device struct {
	Index     string `json:"index"`
	UUID      string `json:"uuid"`
	BDF       string `json:"pci_bus_id"`
	Name      string `json:"name"`
	Driver    string `json:"driver_version"`
	DeviceID  string `json:"device_id"`
	MemoryMiB string `json:"memory_mib"`
}

// Discover invokes nvidia-smi directly, without a shell or elevated privileges.
func Discover(ctx context.Context) ([]Device, error) {
	out, err := exec.CommandContext(ctx, "nvidia-smi", "--query-gpu=index,uuid,pci.bus_id,name,driver_version,pci.device_id,memory.total", "--format=csv,noheader,nounits").Output()
	if err != nil {
		return nil, fmt.Errorf("read NVIDIA inventory (requires nvidia-smi): %w", err)
	}
	return ParseInventory(strings.NewReader(string(out)))
}

func ParseInventory(r io.Reader) ([]Device, error) {
	reader := csv.NewReader(r)
	reader.FieldsPerRecord = 7
	reader.TrimLeadingSpace = true
	var devices []Device
	for {
		row, err := reader.Read()
		if err == io.EOF {
			break
		}
		if err != nil {
			return nil, fmt.Errorf("invalid nvidia-smi CSV: %w", err)
		}
		for i := range row {
			row[i] = strings.TrimSpace(row[i])
		}
		id := strings.ToLower(strings.TrimPrefix(strings.ToLower(row[5]), "0x"))
		// nvidia-smi uses 0xDDDD10DE, combining device and vendor identifiers.
		if !regexp.MustCompile(`^[0-9a-f]{4}10de$`).MatchString(id) {
			return nil, fmt.Errorf("unexpected NVIDIA PCI identifier %q", row[5])
		}
		if row[1] == "" || row[2] == "" || row[4] == "" {
			return nil, errors.New("inventory lacks stable identity or driver version")
		}
		devices = append(devices, Device{row[0], row[1], row[2], row[3], row[4], id[:4], row[6]})
	}
	return devices, nil
}

// Select resolves an exact UUID, PCI address, or current inventory index.
// Persisted plans always contain the resolved UUID rather than the index.
func Select(devices []Device, selector string) (Device, error) {
	if len(devices) == 0 {
		return Device{}, errors.New("no NVIDIA GPUs detected")
	}
	if selector == "" {
		if len(devices) == 1 {
			return devices[0], nil
		}
		return Device{}, errors.New("multiple NVIDIA GPUs detected; use --gpu UUID, PCI_BUS_ID, or INDEX (see devices)")
	}
	var matches []Device
	for _, d := range devices {
		if strings.EqualFold(selector, d.UUID) || strings.EqualFold(selector, d.BDF) || selector == d.Index {
			matches = append(matches, d)
		}
	}
	if len(matches) != 1 {
		return Device{}, fmt.Errorf("GPU selector %q must match exactly one device", selector)
	}
	return matches[0], nil
}

type Feature struct {
	ID          string `json:"id"`
	Description string `json:"description"`
}
type Observation struct {
	DeviceID string   `json:"device_id"`
	Model    string   `json:"model"`
	Feature  string   `json:"feature"`
	Status   string   `json:"status"`
	Drivers  []string `json:"qualified_drivers"`
	Evidence string   `json:"evidence"`
	Note     string   `json:"note"`
}
type Matrix struct {
	Schema       int           `json:"schema_version"`
	Features     []Feature     `json:"features"`
	Observations []Observation `json:"observations"`
}

func LoadMatrix(r io.Reader) (Matrix, error) {
	var m Matrix
	dec := json.NewDecoder(r)
	dec.DisallowUnknownFields()
	if err := dec.Decode(&m); err != nil {
		return m, err
	}
	var extra any
	if err := dec.Decode(&extra); err != io.EOF {
		return m, errors.New("matrix must contain exactly one JSON object")
	}
	if m.Schema != 1 {
		return m, errors.New("unsupported matrix schema")
	}
	features := map[string]bool{}
	for _, f := range m.Features {
		if f.ID == "" || features[f.ID] {
			return m, errors.New("empty or duplicate feature ID")
		}
		features[f.ID] = true
	}
	seen := map[string]bool{}
	for _, o := range m.Observations {
		key := o.DeviceID + ":" + o.Feature
		if !regexp.MustCompile(`^[0-9a-f]{4}$`).MatchString(o.DeviceID) || !features[o.Feature] || seen[key] {
			return m, fmt.Errorf("invalid or duplicate observation %q", key)
		}
		seen[key] = true
		if o.Status != "observed" && o.Status != "candidate" && o.Status != "qualified" {
			return m, fmt.Errorf("invalid observation status %q", o.Status)
		}
		if o.Status == "qualified" && (len(o.Drivers) == 0 || o.Evidence == "") {
			return m, errors.New("qualified entries require exact drivers and evidence")
		}
		for _, d := range o.Drivers {
			if !regexp.MustCompile(`^\d+\.\d+(\.\d+)?$`).MatchString(d) {
				return m, fmt.Errorf("invalid exact driver version %q", d)
			}
		}
	}
	return m, nil
}

type Decision struct {
	Feature       string `json:"feature"`
	Compatibility string `json:"compatibility"`
	Reason        string `json:"reason"`
	Evidence      string `json:"evidence,omitempty"`
}
type Plan struct {
	Schema     int        `json:"schema_version"`
	Mode       string     `json:"mode"`
	Device     Device     `json:"device"`
	Selection  string     `json:"feature_selection"`
	Decisions  []Decision `json:"decisions"`
	Executable bool       `json:"executable"`
	Blocker    string     `json:"blocker"`
}

func BuildPlan(m Matrix, d Device, requested []string, mode string) (Plan, error) {
	p := Plan{Schema: 1, Mode: mode, Device: d, Selection: "explicit", Blocker: "planning scaffold: no hardware-changing implementation or persistence installer is provided"}
	known := map[string]bool{}
	for _, f := range m.Features {
		known[f.ID] = true
	}
	if len(requested) == 0 {
		p.Selection = "all-known-features"
		for _, f := range m.Features {
			requested = append(requested, f.ID)
		}
	}
	seen := map[string]bool{}
	for _, id := range requested {
		if !known[id] {
			return p, fmt.Errorf("unknown feature %q; see features", id)
		}
		if seen[id] {
			continue
		}
		seen[id] = true
		result := Decision{Feature: id, Compatibility: "unknown", Reason: "no evidence for this PCI device ID"}
		for _, o := range m.Observations {
			if o.DeviceID != d.DeviceID || o.Feature != id {
				continue
			}
			result.Evidence = o.Evidence
			result.Compatibility = "unqualified"
			result.Reason = o.Status + ": " + o.Note + "; installed driver is not qualified"
			if o.Status == "qualified" {
				for _, driver := range o.Drivers {
					if driver == d.Driver {
						result.Compatibility = "qualified"
						result.Reason = "exact device ID and driver match recorded evidence"
					}
				}
			}
		}
		p.Decisions = append(p.Decisions, result)
	}
	return p, nil
}
