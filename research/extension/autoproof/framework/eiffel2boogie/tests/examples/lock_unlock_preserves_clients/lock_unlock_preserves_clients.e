class
	LOCK_UNLOCK_PRESERVES_CLIENTS

feature -- Regression

	unlock_retains_clients (holder: V_LOCK [ANY]; key: ANY)
		note
			explicit: contracts, wrapping
		require
			wrapped: holder.is_wrapped
			key_locked: holder.locked [key]
			unused_key: ∀ client: holder.observers ¦ attached {V_LOCKER [ANY]} client as c and then not c.locked [key]
			not_a_subject: ∀ k: holder.locked ¦ not k.subjects [key] and k.subjects.is_disjoint (key.subjects)
		local
			clients: MML_SET [ANY]
		do
			clients := holder.observers
			holder.unlock (key)
			check clients_retained: holder.observers = clients end
		ensure
			modify (holder)
			modify_field ("owner", [key, holder.owns])
		end

end
