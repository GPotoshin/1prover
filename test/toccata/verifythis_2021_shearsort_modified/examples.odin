package verifythis_2021_shearsort_modified

import "core:fmt"
import "core:slice"

// odin run test/toccata/verifythis_2021_shearsort
main :: proc() {
	// A 4 by 4 matrix, in the flat n * n form the procedures take.
	n := 4
	m := []int{16, 2, 3, 13, 5, 11, 10, 8, 9, 7, 6, 12, 4, 14, 15, 1}
	orig := slice.clone(m)
	defer delete(orig)
	shear_sort(m, n)
	fmt.println("shearsorted:")
	for i in 0..<n {
		fmt.println(" ", m[i*n:(i+1)*n])
	}
	// The snake order: row i upwards for even i, downwards for odd i, and every row at most every later one.
	for i in 0..<n {
		for j in 0..<n - 1 {
			if i % 2 == 0 {
				assert(m[i*n+j] <= m[i*n+j+1], "an even row goes up")
			} else {
				assert(m[i*n+j] >= m[i*n+j+1], "an odd row goes down")
			}
		}
	}
	for i in 0..<n - 1 {
		for j in 0..<n {
			for k in 0..<n {
				assert(m[i*n+j] <= m[(i+1)*n+k], "a row is at most the one below it")
			}
		}
	}
	// Nothing is lost or made up.
	assert(is_permutation_here(orig, m))

	// transpose of the same matrix, twice, is the matrix itself.
	t := slice.clone(orig)
	defer delete(t)
	for i in 0..<n {
		for j in 0..<n {
			t[i*n+j] = orig[j*n+i]
		}
	}
	transpose(t, n)
	assert(slice.equal(t, orig), "transpose twice is the same matrix")
	fmt.println("verifythis_2021_shearsort_modified: all assertions hold")
}

// The multiset check, in Odin rather than in a clause: sorted copies agree.
is_permutation_here :: proc(a, b: []int) -> bool {
	x := slice.clone(a)
	y := slice.clone(b)
	defer delete(x)
	defer delete(y)
	slice.sort(x)
	slice.sort(y)
	return slice.equal(x, y)
}
