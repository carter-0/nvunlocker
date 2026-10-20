.PHONY: build test check linux
build:
	go build -o bin/nvunlocker ./cmd/nvunlocker
test:
	go test ./...
check:
	go vet ./...
linux:
	GOOS=linux GOARCH=amd64 go build -o bin/nvunlocker-linux-amd64 ./cmd/nvunlocker
