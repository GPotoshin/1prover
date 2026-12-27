package mjrty

// The one with more than half of the votes, if there is one. Every vote is looked at twice at most, and nothing but 'winner' and 'lead' is stored.
/* @Verif
ensures found ==> 2 * count_equal(votes, winner, 0, len(votes)) > len(votes)
ensures !found ==> forall x: T :: 2 * count_equal(votes, x, 0, len(votes)) <= len(votes)
*/
majority :: proc(votes: []$T) -> (winner: T, found: bool) {
	lead := 0
	// @Verif invariant 2 * count_equal(votes, winner, 0, i) <= i + lead
	// @Verif invariant forall x: T :: x != winner ==> 2 * count_equal(votes, x, 0, i) <= i - lead
	for vote, i in votes {
		if lead == 0 do winner = vote
		lead += 1 if vote == winner else -1
	}
	if lead == 0 do return

	lead = 0
	for vote in votes do if vote == winner do lead += 1
	return winner, lead > len(votes) / 2
}
