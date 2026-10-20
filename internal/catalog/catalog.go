// Package catalog embeds the publication's research compatibility inventory.
package catalog

import (
	_ "embed"
	"nvunlocker/internal/core"
	"strings"
)

//go:embed matrix.json
var data string

func Load() (core.Matrix, error) { return core.LoadMatrix(strings.NewReader(data)) }
