# --- Z3 ---------------------------------------------------------------------
# z3/z3.odin does `foreign import z3 "libz3.a"`, so the build needs a libz3.a
# reachable as z3/libz3.a. The tracked z3/libz3.a is a symlink to one machine's
# install and is broken on every other machine, so `make` runs z3-check first:
# if z3/libz3.a already resolves it is used as is; otherwise the usual install
# locations are searched and the first libz3.a found is symlinked into z3/;
# if none is found, make stops with download instructions and nothing builds.
# Developed against Z3 5.1.0; other versions are untested.
# Override the search list:  make Z3_CANDIDATES=/path/to/libz3.a
Z3_CANDIDATES ?= \
	$(wildcard /usr/local/Paquets/z3-*/bin/libz3.a) \
	$(wildcard /usr/local/Paquets/z3-*/lib/libz3.a) \
	/opt/homebrew/opt/z3/lib/libz3.a \
	/opt/homebrew/lib/libz3.a \
	/usr/local/lib/libz3.a \
	/opt/local/lib/libz3.a \
	/usr/lib/libz3.a \
	$(HOME)/lib/libz3.a

.PHONY: z3-check
z3-check:
	@set -e; \
	if [ -e z3/libz3.a ]; then \
		echo "z3: ok, z3/libz3.a resolves"; \
		exit 0; \
	fi; \
	for c in $(Z3_CANDIDATES); do \
		if [ -e "$$c" ]; then \
			ln -sf "$$c" z3/libz3.a; \
			echo "z3: linked z3/libz3.a -> $$c"; \
			exit 0; \
		fi; \
	done; \
	echo "z3: ERROR: no libz3.a found, and z3/libz3.a does not resolve."; \
	echo "z3: odin-prover links Z3 statically through z3/libz3.a (see z3/z3.odin)."; \
	echo "z3: Install Z3 5.1 from https://github.com/Z3Prover/z3/releases (the binary"; \
	echo "z3: packages ship bin/libz3.a), then either:"; \
	echo "z3:   cp /path/to/z3/bin/libz3.a z3/libz3.a"; \
	echo "z3:   ln -s /path/to/z3/bin/libz3.a z3/libz3.a"; \
	echo "z3: or point the build at it: make Z3_CANDIDATES=/path/to/libz3.a"; \
	exit 1

odin-prover: z3-check $(wildcard *.odin learning/* running/*) built_in.odin-prover z3/z3.odin Makefile
	odin build . -extra-linker-flags:"-lc++" -out:odin-prover
	codesign -s - -f ./odin-prover

# Takes a lot longer to build, and loads the files three times as fast. The proofs take as long, that is mostly Z3.
.PHONY: release
release: z3-check
	odin build . -o:speed -extra-linker-flags:"-lc++" -out:odin-prover
	codesign -s - -f ./odin-prover

# Everything in test/wrong whose name ends with _wrong is false. So whatever is printed here is a bug in odin-prover. Once with everything that a proof can use,
# and once without examples: an example that is found early would hide that there is a proof too.
.PHONY: wrong
wrong: odin-prover
	@! ( ./odin-prover test/wrong -no-cache -all; ./odin-prover test/wrong -no-cache -all -without:examples; ./odin-prover test/wrong -no-cache -all -without:examples,lemmas ) | grep "_wrong  *proved"
