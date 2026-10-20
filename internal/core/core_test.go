package core

import (
	"strings"
	"testing"
)

func TestInventory(t *testing.T) {
	devices, err := ParseInventory(strings.NewReader("0, GPU-a, 00000000:01:00.0, NVIDIA GeForce RTX 3090, 580.95.05, 0x220410DE, 24576\n"))
	if err != nil || len(devices) != 1 || devices[0].DeviceID != "2204" {
		t.Fatalf("inventory: %+v %v", devices, err)
	}
	for _, bad := range []string{"0, GPU-a, b, name, 580.95.05, 0xZZZZ10DE, 24576", "0, GPU-a, b, name, 580.95.05, 0x22041002, 24576", "0, GPU-a"} {
		if _, err := ParseInventory(strings.NewReader(bad)); err == nil {
			t.Fatalf("accepted invalid inventory: %s", bad)
		}
	}
}

func TestExplicitSelectionOnMultipleGPUs(t *testing.T) {
	a := Device{Index: "0", UUID: "GPU-a", BDF: "00000000:01:00.0"}
	b := Device{Index: "1", UUID: "GPU-b", BDF: "00000000:02:00.0"}
	if _, err := Select([]Device{a, b}, ""); err == nil {
		t.Fatal("silently selected one of multiple GPUs")
	}
	if _, err := Select(nil, ""); err == nil {
		t.Fatal("accepted empty inventory")
	}
	for _, selector := range []string{"GPU-b", "1", "00000000:02:00.0"} {
		d, err := Select([]Device{a, b}, selector)
		if err != nil || d.UUID != "GPU-b" {
			t.Fatalf("selection %q: %+v %v", selector, d, err)
		}
	}
	if _, err := Select([]Device{a, b}, "GPU-"); err == nil {
		t.Fatal("accepted partial UUID")
	}
	if d, err := Select([]Device{a}, ""); err != nil || d.UUID != "GPU-a" {
		t.Fatal("single-GPU selection failed")
	}
}

func TestDriverQualificationAndNoExecution(t *testing.T) {
	m := Matrix{Features: []Feature{{ID: "test-feature"}}, Observations: []Observation{{DeviceID: "2204", Feature: "test-feature", Status: "qualified", Drivers: []string{"580.95.05"}}}}
	for _, tc := range []struct{ driver, want string }{{"580.95.05", "qualified"}, {"580.95.06", "unqualified"}, {"581.95.05", "unqualified"}} {
		p, err := BuildPlan(m, Device{DeviceID: "2204", Driver: tc.driver}, nil, "apply")
		if err != nil || p.Decisions[0].Compatibility != tc.want || p.Executable {
			t.Fatalf("%s: %+v %v", tc.driver, p, err)
		}
	}
	m.Observations[0].Status = "observed"
	p, _ := BuildPlan(m, Device{DeviceID: "2204", Driver: "580.95.05"}, nil, "install")
	if p.Decisions[0].Compatibility == "qualified" {
		t.Fatal("research observation became release support")
	}
	if _, err := BuildPlan(m, Device{}, []string{"typo"}, "apply"); err == nil {
		t.Fatal("silently ignored unknown feature")
	}
}

func TestStrictMatrix(t *testing.T) {
	for _, bad := range []string{
		`{"schema_version":2}`,
		`{"schema_version":1,"surprise":true}`,
		`{"schema_version":1} {}`,
		`{"schema_version":1,"features":[{"id":"x"}],"observations":[{"device_id":"2204","feature":"x","status":"qualified","qualified_drivers":[]}]}`,
		`{"schema_version":1,"features":[{"id":"x"},{"id":"x"}]}`,
	} {
		if _, err := LoadMatrix(strings.NewReader(bad)); err == nil {
			t.Fatalf("accepted invalid matrix: %s", bad)
		}
	}
}
