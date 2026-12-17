GO ?= GO111MODULE=on CGO_ENABLED=0 go
GO_TEST ?= CGO_ENABLED=1 go

export GO111MODULE=on

TEST_DIR = $(shell pwd)/coverage

clean:
	@rm -rf ${TEST_DIR}
	@$(GO) clean -testcache

dependencies:
	$(GO) mod download

checkstyle:
	golangci-lint cache clean
	golangci-lint run

checkstyle-fix:
	golangci-lint cache clean
	golangci-lint run --fix

test:
	$(GO_TEST) test -race -shuffle on -v ./...
test-coverage:
	@mkdir -p ${TEST_DIR}
	$(GO_TEST) test -coverprofile ${TEST_DIR}/coverage.out -race -shuffle on -v ./...
	@grep -v -E "_generated.go|_test.go" ${TEST_DIR}/coverage.out > ${TEST_DIR}/coverage.final.out || true
	$(GO_TEST) tool cover -func=${TEST_DIR}/coverage.final.out

security:
	govulncheck ./... || true

build:
	$(GO) build ./...

.PHONY: clean \
	dependencies \
	checkstyle \
	checkstyle-fix \
	test test-coverage \
	security \
	build
