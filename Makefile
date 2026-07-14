.PHONY: build install-local test clean

build:
	go build -o bin/notifier ./cmd/notifier

install-local: build
	jin plugin install --link .

test:
	go test ./...

clean:
	rm -rf bin/
