.PHONY: gen lint clean test

gen:
	buf generate

lint:
	buf lint
	buf format -d --exit-code

clean:
	rm -rf gen/

test: gen
	go build ./gen/...
