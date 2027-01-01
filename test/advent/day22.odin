package advent

// A wizard wins with spells. Which way to win costs the least? Some spells go on for a few turns.

Spell :: enum { Missile, Drain, Shield, Poison, Recharge }

Fight :: struct {
	points, mana, boss, damage: int,
	shield, poison, recharge: int, // the turns that are left
}

TOO_MUCH :: 1000000

/* @Verif
cost :: func(spell: Spell) -> int { switch spell { case .Missile: 53  case .Drain: 73  case .Shield: 113  case .Poison: 173  case .Recharge: 229 } }

// what goes on at the beginning of a turn
after_effects :: func(f: Fight) -> Fight {
	Fight{f.points, f.mana + (101 if f.recharge > 0 else 0), f.boss - (3 if f.poison > 0 else 0), f.damage, max(0, f.shield - 1), max(0, f.poison - 1), max(0, f.recharge - 1)}
}
after_spell :: func(f: Fight, spell: Spell) -> Fight {
	switch spell {
	case .Missile: Fight{f.points, f.mana - 53, f.boss - 4, f.damage, f.shield, f.poison, f.recharge}
	case .Drain: Fight{f.points + 2, f.mana - 73, f.boss - 2, f.damage, f.shield, f.poison, f.recharge}
	case .Shield: Fight{f.points, f.mana - 113, f.boss, f.damage, 6, f.poison, f.recharge}
	case .Poison: Fight{f.points, f.mana - 173, f.boss, f.damage, f.shield, 6, f.recharge}
	case .Recharge: Fight{f.points, f.mana - 229, f.boss, f.damage, f.shield, f.poison, 5}
	}
}
can_cast :: pred(f: Fight, spell: Spell) {
	cost(spell) <= f.mana && !(spell == .Shield && f.shield > 0) && !(spell == .Poison && f.poison > 0) && !(spell == .Recharge && f.recharge > 0)
}
after_boss :: func(f: Fight) -> Fight {
	Fight{f.points - max(1, f.damage - (7 if f.shield > 0 else 0)), f.mana, f.boss, f.damage, f.shield, f.poison, f.recharge}
}
// The wizard can win in so many rounds and spend exactly this.
can_win :: pred(f: Fight, rounds: int, spent: Zahl) -> bool {
	spent == 0 if f.boss <= 0 else rounds > 0 && f.points > 0 && (spent == 0 if after_effects(f).boss <= 0 else exists spell: Spell :: can_cast(after_effects(f), spell) && can_win(after_round(f, spell), rounds - 1, spent - cost(spell)))
}
after_round :: func(f: Fight, spell: Spell) -> Fight { after_boss(after_effects(after_spell(after_effects(f), spell))) }
*/

// @Verif ensures result == after_effects(f)
apply_effects :: proc(f: Fight) -> Fight {
	f := f
	if f.recharge > 0 do f.mana += 101
	if f.poison > 0 do f.boss -= 3
	f.shield, f.poison, f.recharge = max(0, f.shield - 1), max(0, f.poison - 1), max(0, f.recharge - 1)
	return f
}

// @Verif ensures result == after_spell(f, spell)
cast_spell :: proc(f: Fight, spell: Spell) -> Fight {
	f := f
	switch spell {
	case .Missile: f.mana, f.boss = f.mana - 53, f.boss - 4
	case .Drain: f.mana, f.boss, f.points = f.mana - 73, f.boss - 2, f.points + 2
	case .Shield: f.mana, f.shield = f.mana - 113, 6
	case .Poison: f.mana, f.poison = f.mana - 173, 6
	case .Recharge: f.mana, f.recharge = f.mana - 229, 5
	}
	return f
}

// @Verif ensures result == after_boss(f)
boss_hits :: proc(f: Fight) -> Fight {
	f := f
	f.points -= max(1, f.damage - (7 if f.shield > 0 else 0))
	return f
}

// @Verif ensures result == after_round(f, spell)
play_round :: proc(f: Fight, spell: Spell) -> Fight { return boss_hits(apply_effects(cast_spell(apply_effects(f), spell))) }

// The least that is enough to win in so many rounds, or TOO_MUCH
// @Verif requires 0 <= rounds
// @Verif ensures 0 <= result && result <= TOO_MUCH && (result == TOO_MUCH || can_win(f, rounds, result))
// @Verif ensures forall spent: Zahl :: can_win(f, rounds, spent) ==> result <= spent
least_mana :: proc(f: Fight, rounds: int) -> int {
	if f.boss <= 0 do return 0
	if rounds == 0 || f.points <= 0 do return TOO_MUCH
	now := apply_effects(f)
	if now.boss <= 0 do return 0
	least := TOO_MUCH
	for spell in Spell {
		if !castable(now, spell) do continue
		least = min(least, mana_for(spell) + least_mana(play_round(f, spell), rounds - 1))
	}
	return least
}

// @Verif ensures result == cost(spell)
mana_for :: proc(spell: Spell) -> int {
	switch spell {
	case .Missile: return 53
	case .Drain: return 73
	case .Shield: return 113
	case .Poison: return 173
	case .Recharge: return 229
	}
	return 0
}

// @Verif ensures result == can_cast(f, spell)
castable :: proc(f: Fight, spell: Spell) -> bool {
	if mana_for(spell) > f.mana do return false
	#partial switch spell {
	case .Shield: return f.shield <= 0
	case .Poison: return f.poison <= 0
	case .Recharge: return f.recharge <= 0
	}
	return true
}
