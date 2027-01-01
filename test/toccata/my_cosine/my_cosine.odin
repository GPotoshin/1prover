package my_cosine

/*
The cosine of a small number. There are two errors: 1 - x^2/2 isn't the cosine, and it is rounded three times. After the proof in Why3:
https://toccata.gitlabpages.inria.fr/toccata/gallery/my_cosine.en.html
*/

// @Verif @Real requires abs(x) <= 1.0 / (1 << 5)
// @Verif @Real ensures abs(result - cos(x)) <= 1.0 / (1 << 23)
my_cosine :: proc(x: f32) -> f32 {
	return 1 - x * x * 0.5
}
