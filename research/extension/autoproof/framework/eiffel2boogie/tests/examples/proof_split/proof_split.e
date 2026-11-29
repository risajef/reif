class
	PROOF_SPLIT

feature -- Tests

	proved_check (n: INTEGER)
			-- A check at a proof boundary still contributes its proved fact.
		require
			nonnegative: n >= 0
		do
			check split_here: n >= 0 end
		ensure
			nonnegative: n >= 0
		end

	unproved_check
			-- A proof boundary does not turn an assertion into an assumption.
		do
			check split_here: False end
		end

	proved_invariant
			-- Partition invariant checks on wrap without changing their meaning.
		note
			split_invariants: "nonnegative_value"
		do
			value := 1
		end

	unproved_invariant
			-- A partitioned invariant clause still has to be proved.
		note
			split_invariants: "nonnegative_value"
		do
			value := -1
		end

feature {NONE} -- Implementation

	value: INTEGER

invariant
	nonnegative_value: value >= 0

end
