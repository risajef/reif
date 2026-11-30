class
	LOCK_PRESERVES_CACHED_HASHES

feature -- Regression

	add_key (holder: V_HASH_LOCK [V_HASHABLE]; key: V_HASHABLE)
		note
			explicit: contracts, wrapping
		require
			holder_wrapped: holder.is_wrapped
			key_wrapped: key.is_wrapped
			subjects_wrapped: ∀ s: key.subjects ¦ s.is_wrapped
			key_distinct: key /= holder and not key.subjects [holder]
		local
			expected: MML_MAP [V_HASHABLE, INTEGER]
		do
			expected := holder.hash.updated (key, key.hash_code_)
			holder.lock (key)
			check hash_updated: holder.hash = expected end
		ensure
			modify (holder)
			modify_field ("owner", [key, key.subjects, holder.owns])
		end

end
