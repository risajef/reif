class
	ARRAY_GROWTH_BOUNDARIES

feature -- Tests

	highest_index
		local
			values: V_ARRAY [INTEGER]
			highest: INTEGER
		do
			highest := {INTEGER}.max_value
			create values.make (1, 1)
			values.resize (highest, highest)
			values.force (7, highest)
			check single_item: values.count = 1 and then values [highest] = 7 end
		end

end
