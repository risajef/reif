class
	UNLOCK_PRESERVES_CACHE

feature -- Regression

	object_key (holder: V_LOCK [ANY]; key: ANY)
		note
			explicit: contracts, wrapping
		require
			wrapped: holder.is_wrapped
			key_locked: holder.locked [key]
			unused_key: ∀ client: holder.observers ¦ attached {V_LOCKER [ANY]} client as c and then not c.locked [key]
			not_a_subject: ∀ k: holder.locked ¦ not k.subjects [key] and k.subjects.is_disjoint (key.subjects)
		local
			equal_keys: MML_RELATION [ANY, ANY]
		do
			equal_keys := holder.equivalence
			holder.unlock (key)
			check equivalence_preserved: holder.equivalence = equal_keys end
		ensure
			modify (holder)
			modify_field ("owner", [key, holder.owns])
		end

	string_key (holder: V_LOCK_STRING; key: V_STRING)
		note
			explicit: contracts, wrapping
		require
			wrapped: holder.is_wrapped
			key_locked: holder.locked [key]
			unused_key: ∀ client: holder.observers ¦ attached {V_LOCKER_STRING} client as c and then not c.locked [key]
			not_a_subject: ∀ k: holder.locked ¦ not k.subjects [key] and k.subjects.is_disjoint (key.subjects)
		local
			equal_keys: MML_RELATION [V_STRING, V_STRING]
		do
			equal_keys := holder.equivalence
			holder.unlock (key)
			check equivalence_preserved: holder.equivalence = equal_keys end
		ensure
			modify (holder)
			modify_field ("owner", [key, holder.owns])
		end

	hash_key (holder: V_HASH_LOCK [V_HASHABLE]; key: V_HASHABLE)
		note
			explicit: contracts, wrapping
		require
			wrapped: holder.is_wrapped
			key_locked: holder.locked [key]
			unused_key: ∀ client: holder.observers ¦ attached {V_LOCKER [V_HASHABLE]} client as c and then not c.locked [key]
			not_a_subject: ∀ k: holder.locked ¦ not k.subjects [key] and k.subjects.is_disjoint (key.subjects)
		local
			equal_keys: MML_RELATION [V_HASHABLE, V_HASHABLE]
			hash_codes: MML_MAP [V_HASHABLE, INTEGER]
		do
			equal_keys := holder.equivalence
			hash_codes := holder.hash
			holder.unlock (key)
			check equivalence_preserved: holder.equivalence = equal_keys end
			check hash_preserved: holder.hash = hash_codes end
		ensure
			modify (holder)
			modify_field ("owner", [key, holder.owns])
		end

end
