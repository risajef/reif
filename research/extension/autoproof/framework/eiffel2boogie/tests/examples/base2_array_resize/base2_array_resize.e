class
	BASE2_ARRAY_RESIZE

feature -- Tests

	shrink_with_new_lower_bound (value: ANY): ANY
			-- An item at a high old model index survives shrinking the array.
		require
			attached_value: value /= Void
		local
			array: V_ARRAY [ANY]
		do
			create array.make_filled (1, 10, value)
			array.resize (8, 9)
			Result := array [8]
		ensure
			item_preserved: Result = value
		end

end
