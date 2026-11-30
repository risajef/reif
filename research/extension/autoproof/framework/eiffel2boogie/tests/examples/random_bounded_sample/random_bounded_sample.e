class
	RANDOM_BOUNDED_SAMPLE

feature -- Regression

	full_range_uses_raw_value (random: V_RANDOM)
		local
			a, b: INTEGER
		do
			a := random.item
			b := random.bounded_item ({INTEGER}.min_value, {INTEGER}.max_value)
			check same_value: a = b end
		end

end
