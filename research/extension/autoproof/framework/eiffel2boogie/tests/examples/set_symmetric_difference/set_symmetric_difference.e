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

end
