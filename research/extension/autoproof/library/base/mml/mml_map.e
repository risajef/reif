note
	description: "Finite maps."
	author: "Nadia Polikarpova"
	revised_by: "Alexander Kogtenkov"
	theory: "map.bpl", "sequence.bpl", "bag.bpl", "relation.bpl", "set.bpl", "pair.bpl"
	maps_to: "Map"
	type_properties: "Map#DomainType", "Map#RangeType"

class
	MML_MAP [K, V]

inherit
	ITERABLE [K]
		redefine
			default_create,
			is_equal
		end

create
	default_create,
	singleton,
	make_from_arrays

feature {NONE} -- Initialization

	default_create
			-- Create an empty map.
		note
			maps_to: "Map#Empty"
		do
			create keys.make (1, 0)
			create values.make (1, 0)
		end

	singleton (k: K; x: V)
			-- Create a map with just one key-value pair <`k', `x'>.
		do
			create keys.make_filled (k, 1, 1)
			create values.make_filled (x, 1, 1)
		end

	make_from_arrays (ks: ARRAY [K]; vs: ARRAY [V])
			-- Create with predefined arrays.
		require
			same_lower: ks.lower = vs.lower
			same_upper: ks.upper = vs.upper
			start_from_one: ks.lower = 1
			-- ks_has_no_duplicates: ks.to_mml_bag.is_constant (1)
		do
			keys := ks
			values := vs
		end

feature -- Properties

	has (x: V): BOOLEAN
			-- Is value `x' contained?
		do
			-- Result := values.exists (agent meq_value (x, ?))
			Result := values.has (x)
		end

	is_empty: BOOLEAN
			-- Is map empty?
		do
			Result := keys.is_empty
		end

	is_constant (c: V): BOOLEAN
			-- Are all values equal to `c'?
		do
			Result := values.for_all (agent meq_value (c, ?))
		end

feature -- Elements

	item alias "[]" (k: K): V
			-- Value associated with `k'.
		require
			in_domain: domain [k]
		local
			i: INTEGER
		do
			i := first_key_index (k)
			if i > 0  then
				Result := values [i]
			else
				Result := ({V}).default
			end
		end

feature -- Conversion

	domain: MML_SET [K]
			-- Set of keys.
		do
			-- check is_executable: False then end
			create Result.make_from_array (keys)
		end

	range: MML_SET [V]
			-- Set of values.
		local
			i: INTEGER
		do
			create Result
			from
				i := 1
			until
				i > values.count
			loop
				Result := Result & values [i]
				i := i + 1
			end
		end

	image (subdomain: MML_SET [K]): MML_SET [V]
			-- Set of values corresponding to keys in `subdomain'.
		require
			in_domain: subdomain <= domain
		do
			-- check is_executable: False then end
			Result := restricted (subdomain).range
		end

	sequence_image (s: MML_SEQUENCE [K]): MML_SEQUENCE [V]
			-- Sequence of images of `s' elements under `Current'.
		require
			range_in_domain: s.range <= domain
		local
			i: INTEGER
			a: ARRAY [V]
		do
			create a.make (1, s.count)
			from
				i := 1
			until
				i > s.count
			loop
				if domain [s [i]] then
					a [i] := item (s [i])
					i := i + 1
				end
			end
			create Result.make_from_array (a)
		end

	to_bag: MML_BAG [V]
			-- Bag of map values.
		local
			i: INTEGER
		do
			from
				create Result
				i := 1
			until
				i > values.count
			loop
				Result := Result & values [i]
				i := i + 1
			end
			-- check is_executable: False then end
		end

feature -- Measurement

	count: INTEGER
			-- Map cardinality.
		note
			maps_to: "Map#Card"
		do
			Result := keys.count
		end

feature -- Comparison

	is_equal (a_other: like Current): BOOLEAN
			-- Does `a_other' contain the same key-value pairs as `Current'?
		note
			maps_to: "Map#Equal"
		local
			i, j: INTEGER
		do
			Result := count = a_other.count
			from i := 1 until i > count or else not Result loop
				j := a_other.first_key_index (keys [i])
				Result := j > 0 and then meq_value (values [i], a_other.values [j])
				i := i + 1
			end
		end

	is_disjoint (a_other: like Current): BOOLEAN
			-- Do `a_other' and `Current' have disjoint domains?
		note
			maps_to: "Map#Disjoint"
		local
			i: INTEGER
		do
			Result := True
			from i := 1 until i > count or else not Result loop
				Result := a_other.first_key_index (keys [i]) = 0
				i := i + 1
			end
		end

feature -- Modification

	updated (k: K; x: V): MML_MAP [K, V]
			-- Current map with `x' associated with `k'.
			-- If `k' already exists, the value is replaced, otherwise added.
		note
			maps_to: "Map#Update"
		local
			i: INTEGER
			ks: ARRAY [K]
			vs: ARRAY [V]
		do
			i := first_key_index (k)
			if i > 0 then
				vs := values.twin
				vs [i] := x
				create Result.make_from_arrays (keys, vs)
			else
				create ks.make (1, keys.count + 1)
				ks.subcopy (keys, 1, keys.count, 1)
				ks [ks.count] := k
				create vs.make (1, values.count + 1)
				vs.subcopy (values, 1, values.count, 1)
				vs [vs.count] := x
				create Result.make_from_arrays (ks, vs)
			end
		end

	first_key_index (k: K): INTEGER
			-- Index of `k', or zero if absent.
		local
			i: INTEGER
		do
			from i := 1 until i > keys.count or else Result /= 0 loop
				if meq_key (keys [i], k) then
					Result := i
				end
				i := i + 1
			end
		end

	removed (k: K): MML_MAP [K, V]
			-- Current map without the key `k' and the corresponding value.
			-- If `k' doesn't exist, current map.
		local
			ks: ARRAY [K]
			vs: ARRAY [V]
			i: INTEGER
		do
			    -- i := keys.index_satisfying (agent meq_key (k, ?))
				-- get the index of the first occurrence of `k'
				i := first_key_index (k)
			if i > 0 then
				create ks.make (1, keys.count - 1)
				create vs.make (1, values.count - 1)
				ks.subcopy (keys, 1, i - 1, 1)
				ks.subcopy (keys, i + 1, keys.count, i)
				vs.subcopy (values, 1, i - 1, 1)
				vs.subcopy (values, i + 1, values.count, i)
				create Result.make_from_arrays (ks, vs)
			else
				Result := Current
			end
		end

	restricted alias "|" (subdomain: MML_SET [K]): MML_MAP [K, V]
			-- Map that consists of all key-value pairs in `Current' whose key is in `subdomain'.
		local
			i, j: INTEGER
			ks: ARRAY [K]
			vs: ARRAY [V]
		do
			create ks.make (1, keys.count)
			create vs.make (1, values.count)
			from
				i := 1
				j := 1
			until
				i > keys.count
			loop
				if subdomain [keys [i]] then
					ks [j] := keys [i]
					vs [j] := values [i]
					j := j + 1
				end
				i := i + 1
			end
			ks.resize (1, j - 1)
			vs.resize (1, j - 1)
			create Result.make_from_arrays (ks, vs)
		end

	override alias "+" (other: MML_MAP [K, V]): MML_MAP [K, V]
			-- Map that is equal to `other' on its domain and to `Current' on its domain minus the domain of `other'.
		local
			i, j: INTEGER
			ks: ARRAY [K]
			vs: ARRAY [V]
		do
			create ks.make (1, keys.count + other.keys.count)
			create vs.make (1, values.count + other.values.count)
			ks.subcopy (other.keys, 1, other.keys.count, 1)
			vs.subcopy (other.values, 1, other.values.count, 1)
			from
				i := 1
				j := other.keys.count + 1
			until
				i > keys.count
			loop
				if not other.domain [keys [i]] then
					ks [j] := keys [i]
					vs [j] := values [i]
					j := j + 1
				end
				i := i + 1
			end
			ks.resize (1, j - 1)
			vs.resize (1, j - 1)
			create Result.make_from_arrays (ks, vs)
		end

	inverse: MML_RELATION [V, K]
			-- Relation consisting of inverted pairs from `Current'.
		do
			-- check is_executable: False then end
			create Result.make_from_arrays (values, keys)
		end

feature -- Iterable implementation

	keys: ARRAY [K]
			-- Storage for keys.

	values: ARRAY [V]
			-- Storage for values.

	meq_key (k1, k2: K): BOOLEAN
			-- Are `k1' and `k2' mathematically equal?
			-- Use object equality for generic values, including Void.
		do
			Result := k1 ~ k2
		end

	meq_value (v1, v2: V): BOOLEAN
			-- Are `v1' and `v2' mathematically equal?
			-- Use object equality for generic values, including Void.
		do
			Result := v1 ~ v2
		end

	new_cursor: ITERATION_CURSOR [K]
			-- <Precursor>
		note
			maps_to: "Map#Domain"
		do
			check is_executable: False then end
		end

feature -- Convenience

	empty_map: MML_MAP [K, V]
			-- Empty map.
			-- Can be used as `{MML_MAP [K, V]}.empty_map'.
		note
			maps_to: "Map#Empty"
		external "C inline"
		alias
			"[
				return NULL;
			]"
		end

feature -- Lemmas

	lemma_sequence_image_bag (seq: MML_SEQUENCE [K])
			-- If `seq' has no duplicates, its image under this map has the same elements
			-- as the restriction of this map onto `seq's range.
		note
			status: lemma
		require
			seq.range <= domain
			seq.no_duplicates
			decreases (seq)
		do
			if not seq.is_empty then
				lemma_sequence_image_bag (seq.but_last)
				check sequence_image (seq) = sequence_image (seq.but_last) & item (seq.last) end
				check (Current | seq.range) = (Current | seq.but_last.range).updated (seq.last, item (seq.last)) end
			end
		ensure
			sequence_image (seq).to_bag ~ (Current | seq.range).to_bag
		end

invariant
	same_lower: keys.lower = values.lower
	same_upper: keys.upper = values.upper
	start_from_one: keys.lower = 1

end
