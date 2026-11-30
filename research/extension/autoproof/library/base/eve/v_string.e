note
	description: "Version of STRING for use in verification."
	model: sequence

frozen class
	V_STRING

inherit
	V_HASHABLE
		redefine
			is_equal_,
			out
		end

create
	make_from_string,
	make_from_v_string,
	init

convert
	make_from_string ({STRING})

feature {NONE} -- Initialization

	make_from_string (a_string: STRING)
			-- Initialize with a copy of `a_string'.
		note
			status: creator
			status: skip
		require
			source_closed: a_string.closed
			reads (a_string)
		do
			internal_string := a_string.twin
		ensure
			copied_characters: sequence = characters_of (a_string)
		end

	make_from_v_string (a_string: V_STRING)
			-- Initialize with `a_string'.
		note
			status: creator
			status: skip
			explicit: contracts
		require
			a_string_not_void: a_string /= Void
		do
			internal_string := a_string.out
		ensure
			same_string: sequence = a_string.sequence
			default_is_wrapped: is_wrapped
		end

	init (a_sequence: MML_SEQUENCE [CHARACTER])
			-- Initialize with `a_sequence'.
		note
			status: ghost, creator
			status: skip
		do
			sequence := a_sequence
			check is_executable: False then end
		ensure
			same_string: sequence = a_sequence
		end

feature -- Access

	count: INTEGER
			-- Lenght of string.
		note
			status: skip
		require
			reads (Current)
		do
			Result := internal_string.count
		ensure
			definition: Result = sequence.count
		end

	item alias "[]" (i: INTEGER): CHARACTER
			-- Character at position `i'.
		note
			status: skip
		require
			1 <= i and i <= sequence.count
			reads (Current)
		do
			Result := internal_string.item (i)
		ensure
			definition: Result = sequence.item (i)
		end

	substring (i, j: INTEGER): V_STRING
			-- Substring from `i' to `j' (included).
		note
			status: impure, skip
		require
			1 <= i and i <= j+1 and j <= sequence.count
			reads (Current)
		do
			Result := internal_string.substring (i, j)
		ensure
			is_fresh: Result.is_fresh
			definition: Result.sequence = sequence.interval (i, j)
			modify ([])
		end

	head (n: INTEGER): V_STRING
			-- Copy of the first `n' characters, or the entire string if shorter.
		note
			status: impure
		require
			non_negative: n >= 0
			reads (Current)
		do
			Result := substring (1, n.min (count))
		ensure
			fresh: Result.is_fresh
			definition: Result.sequence = sequence.front (n)
			modify ([])
		end

	tail (n: INTEGER): V_STRING
			-- Copy of the last `n' characters, or the entire string if shorter.
		note
			status: impure
		require
			non_negative: n >= 0
			reads (Current)
		do
			if n = 0 then
				Result := substring (1, 0)
			else
				Result := substring (count - n.min (count) + 1, count)
			end
		ensure
			fresh: Result.is_fresh
			definition: Result.sequence = sequence.tail (sequence.count - n.min (sequence.count) + 1)
			modify ([])
		end

feature -- Status report

	is_empty: BOOLEAN
			-- Is string empty?
		note
			status: skip
		require
			reads (Current)
		do
			Result := internal_string.is_empty
		ensure
			definition: Result = sequence.is_empty
		end

	starts_with (other: V_STRING): BOOLEAN
			-- Does this string start with `other'?
		require
			current_closed: closed
			other_closed: other.closed
			reads (Current, other)
		do
			Result := other.count <= count and then matches_at (other, 1)
		ensure
			definition: Result = other.sequence.is_prefix_of (sequence)
		end

	ends_with (other: V_STRING): BOOLEAN
			-- Does this string end with `other'?
		require
			current_closed: closed
			other_closed: other.closed
			reads (Current, other)
		do
			if other.is_empty then
				Result := True
			elseif other.count <= count then
				Result := matches_at (other, count - other.count + 1)
			end
		ensure
			definition: Result = (other.sequence.count <= sequence.count and then
				sequence.tail (sequence.count - other.sequence.count + 1) = other.sequence)
		end

	same_string (other: V_STRING): BOOLEAN
			-- Does `other' have the same characters in the same order?
		require
			current_closed: closed
			other_closed: other.closed
			reads (Current, other)
		do
			Result := count = other.count and then matches_at (other, 1)
		ensure
			definition: Result = (sequence = other.sequence)
		end

	is_equal_ (other: like Current): BOOLEAN
			-- Does `other' have the same characters in the same order?
		do
			Result := same_string (other)
		end

	is_less alias "<" (other: V_STRING): BOOLEAN
			-- Does this string come before `other' in character-code order?
		require
			current_closed: closed
			other_closed: other.closed
			reads (Current, other)
		local
			i, limit: INTEGER
			different: BOOLEAN
			left, right: CHARACTER
		do
			limit := count.min (other.count)
			from
			invariant
				modify ([])
				limit = sequence.count.min (other.sequence.count)
				0 <= i and i <= limit
				if different then
					i >= 1 and then sequence [i] /= other.sequence [i] and
					Result = (sequence [i].code < other.sequence [i].code)
				else
					not Result
				end
				∀ k: 1 |..| (if different then i - 1 else i end) ¦ sequence [k] = other.sequence [k]
			until
				i = limit or different
			loop
				i := i + 1
				left := item (i)
				right := other.item (i)
				different := left /= right
				Result := left.code < right.code
			variant
				limit - i
			end
			if not different then
				check split_here: ∀ k: 1 |..| limit ¦ sequence [k] = other.sequence [k] end
				Result := count < other.count
			else
				check split_here: sequence.front (i - 1) = other.sequence.front (i - 1) end
			end
		ensure
			less: Result implies (sequence.count < other.sequence.count and then
				(∀ k: 1 |..| sequence.count ¦ sequence [k] = other.sequence [k])) or else
				(∃ k: 1 |..| sequence.count.min (other.sequence.count) ¦
					sequence [k].code < other.sequence [k].code and then sequence.front (k - 1) = other.sequence.front (k - 1))
			not_less: not Result implies (other.sequence.count <= sequence.count and then
				(∀ k: 1 |..| other.sequence.count ¦ sequence [k] = other.sequence [k])) or else
				(∃ k: 1 |..| sequence.count.min (other.sequence.count) ¦
					other.sequence [k].code < sequence [k].code and then sequence.front (k - 1) = other.sequence.front (k - 1))
		end

	is_case_insensitive_equal (other: V_STRING): BOOLEAN
			-- Do the strings have equal characters after Latin-1 case folding?
		require
			current_closed: closed
			other_closed: other.closed
			reads (Current, other)
		local
			i, length: INTEGER
		do
			length := count
			if length = other.count then
				from
					Result := True
				invariant
					modify ([])
					length = sequence.count and length = other.sequence.count
					0 <= i and i <= length
					if Result then
						∀ k: 1 |..| i ¦ folded_code (sequence [k].code) = folded_code (other.sequence [k].code)
					else
						i >= 1 and then folded_code (sequence [i].code) /= folded_code (other.sequence [i].code)
					end
				until
					i = length or not Result
				loop
					i := i + 1
					Result := folded_code (item (i).code) = folded_code (other.item (i).code)
				variant
					length - i
				end
			end
		ensure
			definition: Result = (sequence.count = other.sequence.count and then
				(∀ k: 1 |..| sequence.count ¦ folded_code (sequence [k].code) = folded_code (other.sequence [k].code)))
		end

	has_substring (other: V_STRING): BOOLEAN
			-- Does `other' occur anywhere in this string?
		require
			current_closed: closed
			other_closed: other.closed
			reads (Current, other)
		local
			position: INTEGER
		do
			position := substring_index (other, 1)
			Result := position /= 0
			if Result and not other.is_empty then
				check sequence.interval (position, position - 1 + other.sequence.count) = other.sequence end
			end
		ensure
			definition: Result = (other.sequence.is_empty or else
				(∃ i: 1 |..| (sequence.count - other.sequence.count + 1) ¦
					sequence.interval (i, i - 1 + other.sequence.count) = other.sequence))
		end

	substring_index (other: V_STRING; start_index: INTEGER): INTEGER
			-- First occurrence of `other' from `start_index', or zero if absent.
			-- An empty string matches at `start_index'.
		require
			valid_start: 1 <= start_index and start_index - 1 <= sequence.count
			current_closed: closed
			other_closed: other.closed
			reads (Current, other)
		local
			last_miss, candidate, last_start, other_count: INTEGER
		do
			other_count := other.count
			if other_count = 0 then
				Result := start_index
			else
				last_start := count - other_count + 1
				from
					last_miss := start_index - 1
				invariant
					modify ([])
					other_count = other.sequence.count and other_count > 0
					last_start = sequence.count - other_count + 1
					start_index - 1 <= last_miss and last_miss <= last_start.max (start_index - 1)
					Result /= 0 implies start_index <= Result and Result = last_miss + 1 and Result <= last_start and
						sequence.interval (Result, Result - 1 + other_count) = other.sequence
					missed_in (sequence, other.sequence, start_index, last_miss)
				until
					last_miss >= last_start or Result /= 0
				loop
					candidate := last_miss + 1
					if matches_at (other, candidate) then
						Result := candidate
					else
						check sequence.interval (candidate, candidate - 1 + other_count) /= other.sequence end
						lemma_extend_search (other, start_index, candidate)
						last_miss := candidate
					end
				variant
					if Result = 0 then last_start.max (start_index - 1) - last_miss else 0 end
				end
				if Result = 0 then
					check split_here: last_start <= last_miss end
				else
					check split_here: last_miss = Result - 1 end
				end
			end
		ensure
			empty_match: other.sequence.is_empty implies Result = start_index
			match: not other.sequence.is_empty and Result /= 0 implies
				start_index <= Result and Result <= sequence.count - other.sequence.count + 1 and
				sequence.interval (Result, Result - 1 + other.sequence.count) = other.sequence
			no_match: not other.sequence.is_empty and Result = 0 implies
				missed_in (sequence, other.sequence, start_index, sequence.count - other.sequence.count + 1)
			first_match: not other.sequence.is_empty and Result /= 0 implies
				missed_in (sequence, other.sequence, start_index, Result - 1)
		end

feature {NONE} -- Matching

	missed_in (source, pattern: like sequence; lower, upper: INTEGER): BOOLEAN
			-- Does `pattern' miss every candidate position in the given range?
		note
			status: functional, ghost, static
		require
			reads ([])
		do
			Result := ∀ i: lower |..| upper ¦ source.interval (i, i - 1 + pattern.count) /= pattern
		end

	lemma_extend_search (other: V_STRING; lower, candidate: INTEGER)
			-- Extend the range of unsuccessful positions by one.
		note
			status: lemma
		require
			reads (Current, other)
			valid_bounds: lower <= candidate
			earlier_misses: missed_in (sequence, other.sequence, lower, candidate - 1)
			candidate_misses: sequence.interval (candidate, candidate - 1 + other.sequence.count) /= other.sequence
		do
		ensure
			extended_misses: missed_in (sequence, other.sequence, lower, candidate)
		end

	folded_code (a_code: INTEGER): INTEGER
			-- Lowercase Latin-1 character code, preserving characters with no mapping.
		note
			status: functional, static
		require
			reads ([])
		do
			Result := if (65 <= a_code and a_code <= 90) or (192 <= a_code and a_code <= 222 and a_code /= 215) then
				a_code + 32
			else
				a_code
			end
		end

	matches_at (other: V_STRING; start_index: INTEGER): BOOLEAN
			-- Do all characters of `other' match from `start_index'?
		require
			valid_start: 1 <= start_index
			fits: start_index - 1 <= sequence.count - other.sequence.count
			current_closed: closed
			other_closed: other.closed
			reads (Current, other)
		local
			checked_count, length: INTEGER
		do
			length := other.count
			from
				Result := True
			invariant
				modify ([])
				length = other.sequence.count
				0 <= checked_count and checked_count <= length
				if Result then
					∀ i: 1 |..| checked_count ¦ sequence [start_index - 1 + i] = other.sequence [i]
				else
					checked_count >= 1 and then sequence [start_index - 1 + checked_count] /= other.sequence [checked_count]
				end
			until
				checked_count = length or not Result
			loop
				checked_count := checked_count + 1
				Result := item (start_index - 1 + checked_count) = other.item (checked_count)
			variant
				length - checked_count
			end
		ensure
			definition: Result = (sequence.interval (start_index, start_index - 1 + other.sequence.count) = other.sequence)
		end

feature -- Element change

	append (other: V_STRING)
			-- Append `other' to string.
		note
			status: skip
		require
			other_not_void: other /= Void
			reads (Current, other)
		do
			internal_string.append (other.out)
		ensure
			definition: sequence = old (sequence + other.sequence)
			modify (Current)
		end

	multiply (n: INTEGER)
			-- Multiply content of this string `n' times.
		note
			status: skip
		require
			n >= 1
			representable_length: n.to_integer_64 * count.to_integer_64 < {INTEGER}.max_value
		do
			internal_string.multiply (n)
		ensure
			length: sequence.count = old sequence.count * n
			front_same: sequence.front (old sequence.count) = old sequence
			last_copy: sequence.tail (sequence.count - old sequence.count + 1) = old sequence
			repeated_copies: ∀ i: 0 |..| (n - 1) ¦
				sequence.interval (i * old sequence.count + 1, (i + 1) * old sequence.count) = old sequence
		end

	prepend (other: V_STRING)
			-- Prepend `other' to this string.
		note
			status: skip
		require
			other_not_void: other /= Void
		do
			internal_string.prepend (other.out)
		ensure
			definition: sequence = old (other.sequence + sequence)
		end

	put (c: CHARACTER; i: INTEGER)
			-- Set character at position `i' to `c'.
		note
			status: skip
		require
			i_in_bounds: 1 <= i and i <= sequence.count
		do
			internal_string.put (c, i)
		ensure
			definition: sequence = old sequence.replaced_at (i, c)
		end

feature -- Removal

	remove (i: INTEGER)
			-- Remove character at position `i'.
		note
			status: skip
		require
			i_in_bounds: 1 <= i and i <= sequence.count
		do
			internal_string.remove (i)
		ensure
			definition: sequence = old sequence.removed_at (i)
		end

	remove_tail (n: INTEGER)
			-- Remove up to `n' characters from the end.
		note
			status: skip
		require
			n_not_negative: n >= 0
		do
			internal_string.remove_tail (n)
		ensure
			prefix_retained: sequence = old (sequence.front (sequence.count - n.min (sequence.count)))
		end

	remove_head (n: INTEGER)
			-- Remove up to `n' characters from the beginning.
		note
			status: skip
		require
			n_not_negative: n >= 0
		do
			internal_string.remove_head (n)
		ensure
			all_removed: n >= old sequence.count implies sequence.is_empty
			suffix_retained: n < old sequence.count implies sequence = old (sequence.tail (n + 1))
		end

feature -- Operations

	plus alias "+" (other: V_STRING): V_STRING
			-- Concatenate string and `other'.
		note
			status: impure
		require
			other_not_void: other /= Void
			current_closed: closed
			reads (Current, other)
		do
			create Result.make_from_v_string (Current)
			Result.append (other)
		ensure
			fresh: Result.is_fresh
			wrapped: Result.is_wrapped
			definition: Result.sequence = sequence + other.sequence
			modify ([])
		end

feature -- Hashing

	hash_code: INTEGER
			-- Hash code.
		note
			status: skip
		do
			Result := internal_string.hash_code
		end

feature -- Specification

	sequence: MML_SEQUENCE [CHARACTER]
			-- Sequence of elements.
		note
			status: ghost
		attribute
			check is_executable: False then end
		end

	hash_code_: INTEGER
			-- Hash code in terms of abstract state.
		note
			explicit: contracts
			status: ghost, functional
		do
			Result := hash_of (sequence)
		end

feature {NONE} -- Hash model

	hash_of (characters: like sequence): INTEGER
			-- The base-256 rolling hash used by STRING_8.
		note
			status: functional, ghost, static
		require
			reads ([])
			decreases (characters)
		do
			Result := if characters.is_empty then 0 else
				characters.last.code.to_natural_8.to_integer_32 +
					(if characters.count = 1 then 0 else (hash_of (characters.but_last) \\ 8388593) * 256 end)
			end
		ensure
			non_negative: Result >= 0
		end

feature -- Specification

	is_model_equal (other: like Current): BOOLEAN
			-- Is the abstract state of `Current' equal to that of `other'?
		note
			status: ghost
			explicit: contracts
		do
			Result := sequence = other.sequence
		ensure then
			definition: Result = (sequence = other.sequence)
		end

	lemma_transitive (x: like Current; ys: MML_SET [like Current])
			-- Property that follows from transitivity of `is_model_equal'.
		note
			status: lemma
		do
		end

feature -- Conversion

	out: STRING
			-- Independent copy of the characters as a STRING.
		note
			status: impure, skip
		do
			Result := internal_string.twin
		ensure then
			fresh: Result.is_fresh
			wrapped: Result.is_wrapped
			copied_characters: characters_of (Result) = sequence
			modify ([])
		end

	characters_of (a_string: STRING): MML_SEQUENCE [CHARACTER]
			-- Snapshot of the bytes of `a_string', in order.
		note
			status: skip
			explicit: contracts
		require
			source_closed: a_string.closed
			reads (a_string)
		local
			bytes: ARRAY [CHARACTER]
			i, length: INTEGER
		do
			length := a_string.count
			create bytes.make_filled ('%U', 1, length)
			from
			until
				i = length
			loop
				i := i + 1
				bytes [i] := a_string [i]
			end
			Result := bytes.to_mml_sequence
		ensure
			length_matches: Result.count = a_string.count
			bytes_match: ∀ k: 1 |..| Result.count ¦ Result [k] = a_string [k]
		end

feature {NONE} -- Implementation

	internal_string: STRING
			-- Internal string.

invariant
	internal_string_not_void: internal_string /= Void
	owns_definition: owns = create {MML_SET [ANY]}.singleton (internal_string)

note
	copyright: "Copyright (c) 1984-2018, Eiffel Software and others"
	license: "Eiffel Forum License v2 (see http://www.eiffel.com/licensing/forum.txt)"
	source: "[
			Eiffel Software
			5949 Hollister Ave., Goleta, CA 93117 USA
			Telephone 805-685-1006, Fax 805-685-6869
			Website http://www.eiffel.com
			Customer support http://support.eiffel.com
		]"
end
