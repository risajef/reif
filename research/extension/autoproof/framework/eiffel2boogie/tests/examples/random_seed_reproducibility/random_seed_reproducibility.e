class
	RANDOM_SEED_REPRODUCIBILITY

feature -- Tests

	equal_seeds (seed: NATURAL_64)
		local
			first, second: V_RANDOM
		do
			create first.set_seed (seed)
			create second.set_seed (seed)
			check same_initial_state: first.state = second.state end
			first.forth
			second.forth
			check
				same_next_state: first.state = second.state
				same_integer: first.item = second.item
				same_long_integer: first.long_item = second.long_item
				same_bit: first.fair_bit = second.fair_bit
			end
		end

end
