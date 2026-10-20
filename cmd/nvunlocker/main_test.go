package main

import (
	"bytes"
	"context"
	"encoding/json"
	"nvunlocker/internal/core"
	"testing"
)

func TestCLIPlansWithoutApplying(t *testing.T) {
	discover := func(context.Context) ([]core.Device, error) {
		return []core.Device{{Index: "0", UUID: "GPU-test", BDF: "00000000:01:00.0", DeviceID: "2204", Name: "Test GPU", Driver: "580.95.05"}}, nil
	}
	for _, command := range []string{"apply", "install"} {
		for _, dry := range []bool{false, true} {
			args := []string{command, "--features", "tensor-fp32", "--json"}
			want := 2
			if dry {
				args = append(args, "--dry-run")
				want = 0
			}
			var out, errOut bytes.Buffer
			if code := run(args, &out, &errOut, discover); code != want {
				t.Fatalf("%v: %d %s", args, code, errOut.String())
			}
			var p core.Plan
			if err := json.Unmarshal(out.Bytes(), &p); err != nil || p.Executable || p.Device.UUID != "GPU-test" || len(p.Decisions) != 1 {
				t.Fatalf("invalid plan: %s (%v)", out.String(), err)
			}
		}
	}
}

func TestNoGPUAccessForCatalogCommands(t *testing.T) {
	discover := func(context.Context) ([]core.Device, error) {
		t.Fatal("catalog command queried hardware")
		return nil, nil
	}
	for _, command := range []string{"help", "features", "matrix"} {
		var out, errOut bytes.Buffer
		if code := run([]string{command}, &out, &errOut, discover); code != 0 {
			t.Fatalf("%s: %s", command, errOut.String())
		}
	}
}

func TestCLIRejectsAmbiguousSelection(t *testing.T) {
	discover := func(context.Context) ([]core.Device, error) {
		return []core.Device{{UUID: "GPU-a"}, {UUID: "GPU-b"}}, nil
	}
	var out, errOut bytes.Buffer
	if code := run([]string{"apply", "--dry-run"}, &out, &errOut, discover); code != 1 || out.Len() != 0 {
		t.Fatalf("ambiguous target produced a plan: %s", out.String())
	}
}
