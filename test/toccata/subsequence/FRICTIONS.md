# subsequence

[subsequence](https://toccata.gitlabpages.inria.fr/toccata/gallery/subsequence.en.html). Is one string a subsequence of another?

## How it is proved

Both branches of the specification take one byte from the second string, so its length gets smaller. The lemma `drop_first` says why taking an equal byte at once loses nothing. The specification still allows to skip it.
