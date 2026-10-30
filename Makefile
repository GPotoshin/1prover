fafnir: main.odin Makefile z3/z3.odin
	odin build . -extra-linker-flags:"-lc++"
	codesign -s - -f ./fafnir
