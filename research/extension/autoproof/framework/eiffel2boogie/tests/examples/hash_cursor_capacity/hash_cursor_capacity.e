class
	HASH_CURSOR_CAPACITY [K -> V_HASHABLE]

feature -- Regression

	at_limit (table: V_HASH_TABLE [K, INTEGER])
		note
			explicit: wrapping
		require
			wrapped_table: table.is_wrapped
		local
			cursor: V_HASH_TABLE_ITERATOR [K, INTEGER]
		do
			check table.inv end
			check reserved_after_index: table.map.count < {INTEGER}.max_value end
			cursor := table.new_cursor
			check cursor.inv end
			cursor.go_after
			check after_index: cursor.index_ = table.map.count + 1 end
			table.forget_iterator (cursor)
		ensure
			modify (table)
		end

end
