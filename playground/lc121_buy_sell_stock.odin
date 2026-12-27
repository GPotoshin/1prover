package lc121

/* @Verif
requires forall k in 0..<len(prices) :: 0 <= prices[k] && prices[k] <= 1_000_000_000
ensures result >= 0
ensures forall i in 0..<len(prices), j in i..<len(prices) :: prices[j] - prices[i] <= result
ensures result == 0 || exists i in 0..<len(prices), j in i..<len(prices) :: prices[j] - prices[i] == result
*/
max_profit :: proc(prices: []int) -> int {
	if len(prices) == 0 {
		return 0
	}
	min_price := prices[0]
	best := 0
	for i in 1..<len(prices) {
		if prices[i] < min_price {
			min_price = prices[i]
		} else if prices[i] - min_price > best {
			best = prices[i] - min_price
		}
	}
	return best
}
