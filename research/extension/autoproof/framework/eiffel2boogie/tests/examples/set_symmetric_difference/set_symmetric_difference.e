class
	SET_SYMMETRIC_DIFFERENCE

feature -- Regression

	self_difference (s: V_SET [ANY])
		note
			explicit: wrapping
		require
			set_wrapped: s.is_wrapped
			lock_wrapped: s.lock.is_wrapped
			no_observers: s.observers.is_empty
		do
			s.symmetric_subtract (s)
			check no_common_members: s.set.is_empty end
		ensure
			modify (s)
		end

	distinct_sets (s, other: V_SET [ANY]; shared: ANY)
		note
			explicit: wrapping, contracts
		require
			distinct: s /= other
			set_wrapped: s.is_wrapped
			other_wrapped: other.is_wrapped
			lock_wrapped: s.lock.is_wrapped
			same_lock: s.lock = other.lock
			no_observers: s.observers.is_empty
			shared_in_other: other.set [shared]
			shared_in_set: s.set_has (shared)
			distinct_representatives: not s.set [shared]
			within_cursor_capacity: (other.set - s.lock.equivalence.image (s.set)).count <= {INTEGER}.max_value - 1 - s.set.count
		do
			s.symmetric_subtract (other)
			check no_equivalent_member: not s.set_has (shared) end
		ensure
			modify (s, other)
		end

end
