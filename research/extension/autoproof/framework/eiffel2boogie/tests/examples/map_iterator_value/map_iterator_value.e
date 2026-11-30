class
	MAP_ITERATOR_VALUE

feature -- Regression

	key_value_agree (cursor: V_MAP_ITERATOR [ANY, INTEGER])
		require
			target_wrapped: cursor.target.is_wrapped
			on_item: not cursor.off
		local
			k: ANY
			v: INTEGER
		do
			check cursor.inv end
			k := cursor.key
			v := cursor.item
			check agrees_with_map: v = cursor.target.map [k] end
		end

end
