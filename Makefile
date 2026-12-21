.PHONY: unit riscv-tests clean
unit:
	bash tests/run_unit.sh
riscv-tests:
	bash tests/run_all.sh
clean:
	rm -rf tests/out tests/sim
