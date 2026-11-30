class
	ARRAY2_EMPTY_SHAPE

feature -- Regression

	empty_matrix
		local
			matrix: V_ARRAY2 [INTEGER]
		do
			create matrix.make (0, 0)
			check zero_rows: matrix.row_count = 0 end
		end

	copy_empty_shape
		local
			matrix, empty: V_ARRAY2 [INTEGER]
		do
			create matrix.make_filled (2, 3, 7)
			create empty.make_filled (0, 0, 5)
			matrix.copy_ (empty)
			check empty_shape: matrix.row_count = 0 and matrix.column_count = 0 end
		end

end
