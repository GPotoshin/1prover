package verifythis_2016_matrix_multiplication

// VerifyThis 2016: Strassen's matrix multiplication, task 1 -- the naive n x n matrix product
//
//         int[][] matrixMultiply(int[][] A, int[][] B) {
//            int n = A.length;
//            int[][] C = new int[n][n];
//            for (int i = 0; i < n; i++)
//              for (int k = 0; k < n; k++)
//                for (int j = 0; j < n; j++)
//                  C[i][j] += A[i][k] * B[k][j];
//            return C;
//         }
//
// The Why3 page holds only the challenge statement, so this file is the pseudocode translated. A matrix is flat, row by row:
// element (i, j) is m[i * n + j]. `at` and `sum` are the two predicates the specification needs.

/* @Verif
// `cellsum c n i j`: c[i][j] after the k-loop of the pseudocode has run for every k -- the dot product of the i-th row of A
// and the j-th column of B. It is written as the recursion over k that the innermost loop performs.
dot :: func(a, b: []int, n: int, i: int, j: int, k: int) -> int {
	decreases k
	0 if k <= 0 else dot(a, b, n, i, j, k - 1) + a[i * n + (k - 1)] * b[(k - 1) * n + j]
}
earlier_rows :: lemma(i, j, n: Zahl) {
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures forall r in 0..<i, q in 0..<n :: r * n + q < i * n + j
}
product :: func(a, b: []int, n: int, i: int, j: int) -> int { dot(a, b, n, i, j, n) }
*/

// The dimension bound keeps matrix indices in range. Both dot and the
// implementation use Odin int arithmetic, including overflow in the entries.
// @Verif requires 0 <= n && n <= 24
// @Verif requires len(a) == n * n && len(b) == n * n && len(c) == n * n
// @Verif requires is_disjoint(a, c) && is_disjoint(b, c)
// @Verif requires forall q in 0..<n * n :: c[q] == 0
// @Verif ensures forall i in 0..<n, j in 0..<n :: c[i * n + j] == product(a, b, n, i, j)
matrix_multiply :: proc(a, b, c: []int, n: int) {
	/* @Verif
	invariant 0 <= i && i <= n
	invariant forall r in 0..<i, q in 0..<n :: c[r * n + q] == product(a, b, n, r, q)
	invariant forall t in i * n..<len(c) :: c[t] == 0
	decreases n - i
	*/
	for i in 0 ..< n {
		/* @Verif
		invariant 0 <= i && i < n && 0 <= k && k <= n
		invariant forall r in 0..<i, q in 0..<n :: c[r * n + q] == product(a, b, n, r, q)
		invariant forall q in 0..<n :: c[i * n + q] == dot(a, b, n, i, q, k)
		invariant forall t in (i + 1) * n..<len(c) :: c[t] == 0
		decreases n - k
		*/
		for k in 0 ..< n {
			/* @Verif
			invariant 0 <= i && i < n && 0 <= k && k < n && 0 <= j && j <= n
			invariant forall r in 0..<i, q in 0..<n :: c[r * n + q] == product(a, b, n, r, q)
			invariant forall q in 0..<j :: c[i * n + q] == dot(a, b, n, i, q, k + 1)
			invariant forall q in j..<n :: c[i * n + q] == dot(a, b, n, i, q, k)
			invariant forall t in (i + 1) * n..<len(c) :: c[t] == 0
			decreases n - j
			*/
			for j in 0 ..< n {
				// @Verif use earlier_rows(i, j, n)
				c[i * n + j] += a[i * n + k] * b[k * n + j]
			}
		}
	}
}
