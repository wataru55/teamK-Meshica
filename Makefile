.PHONY: gen
gen:
	cd mobile && make setup
	buf generate proto --template buf.gen.yaml
