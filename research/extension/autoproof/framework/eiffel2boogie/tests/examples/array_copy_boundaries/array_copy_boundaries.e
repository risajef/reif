class
	ARRAY_COPY_BOUNDARIES

feature -- Regression

	copy_last_integer
		local
			source, target, slice: V_ARRAY [INTEGER]
			last: INTEGER
		do
			last := {INTEGER}.max_value
			create source.make_filled (last, last, 7)
			create target.make_filled (last - 1, last, 5)
			target.copy_range (source, last, last, last)
			check copy_value: target.sequence [2] = 7 end
			target.copy_range_within (last, last, last - 1)
			check moved_value: target.sequence [1] = 7 end
			slice := source.subarray (last, last)
			check sliced_value: slice.sequence [1] = 7 end
		end

end
