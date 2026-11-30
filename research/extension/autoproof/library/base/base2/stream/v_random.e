note
	description: "[
		Streams that provide pseudorandom integer values
		(using linear congruential pseudorandom number generator).
	]"
	author: "Nadia Polikarpova."
	revised_by: "Alexander Kogtenkov"
	model: box

class
	V_RANDOM

inherit
	V_INPUT_STREAM [INTEGER]
		redefine
			default_create,
			has_finite_input
		end

create
	default_create,
	set_seed

feature -- Initialization

	default_create
			-- Create a random stream using milliseconds of current time as seed.
		note
			status: creator
			explicit: wrapping
		do
			set_seed (current_time_millis)
		end

	set_seed (seed: NATURAL_64)
			-- Create a random stream with a specified `seed'.
		note
			status: creator
		do
			value := initial_state (seed)
			next_value := next (value)
		ensure
			seeded_state: state = initial_state (seed)
		end

feature -- Access

	item: INTEGER
			-- Random integer.
		do
			Result := random_bits (value, 32)
		ensure then
			state_bits: Result = random_bits (state, 32)
		end

	bounded_item (min, max: INTEGER): INTEGER
			-- Random integer from [min..max].
		require
			bounds_valid: max >= min
		local
			n: NATURAL
		do
			if min = {INTEGER}.min_value and max = {INTEGER}.max_value then
				Result := item
			else
				n := item.to_natural_32 \\ (max.to_integer_64 - min.to_integer_64 + {INTEGER_64} 1).to_natural_32
				Result := (min + n.to_integer_64).to_integer_32
			end
		ensure
			result_in_bounds: min <= Result and Result <= max
			full_range_sample: min = {INTEGER}.min_value and max = {INTEGER}.max_value implies
				Result = random_bits (state, 32)
			bounded_sample: min /= {INTEGER}.min_value or max /= {INTEGER}.max_value implies
				Result = (min.to_integer_64 + (random_bits (state, 32).to_natural_32 \\
					(max.to_integer_64 - min.to_integer_64 + {INTEGER_64} 1).to_natural_32).to_integer_64).to_integer_32
		end

	long_item: INTEGER_64
			-- Random 64-bit integer.
		do
			Result := (random_bits (value, 32).to_integer_64 |<< 32) + random_bits (next_value, 32)
		ensure
			state_bits: Result = (random_bits (state, 32).to_integer_64 |<< 32) + random_bits (next (state), 32)
		end

--	real_item: REAL
--			-- Random real number from [0.0..1.0).
--		do
--			Result := random_bits (value, 24).to_real / (1 |<< 24).to_real
--		ensure
--			result_in_bounds: 0.0 <= Result and Result < 1.0
--		end

--	double_item: DOUBLE
--			-- Random 64-bit real number from [0.0..1.0).
--		do
--			Result := (random_bits (value, 26).to_natural_64 |<< 27 + random_bits (next_value, 27).to_natural_64) /
--				({NATURAL_64} 1 |<< 53).to_real_64
--		ensure
--			result_in_bounds: 0.0 <= Result and Result < 1.0
--		end

	fair_bit: BOOLEAN
			-- Is the highest bit of the current state set?
		do
			Result := random_bits (value, 1) /= 0
		ensure
			state_bit: Result = (random_bits (state, 1) /= 0)
		end

--	unfair_bit (p: REAL): BOOLEAN
--			-- True with probability `p'.
--		require
--			p_is_probability: p >= 0.0 and then p <= 1.0
--		do
--			Result := real_item < p
--		end

feature -- Status report

	off: BOOLEAN
			-- Is current position off scope?
		do
			Result := False
		ensure then
			continuous_stream: not Result
		end

feature -- Cursor movement

	forth
			-- Move one position forward.
		do
			value := next (next_value)
			next_value := next (value)
		ensure then
			advanced_state: state = old (next (next (state)))
		end

feature {NONE} -- Search preparation

	prepare_search
			-- The generator is already at a readable position.
		note
			status: nonvariant
			explicit: contracts, wrapping
		do
		end

feature -- Specification

	has_finite_input: BOOLEAN
			-- The generator can keep producing values.
		note
			status: ghost
			explicit: contracts
		do
			Result := False
		ensure then
			definition: Result = False
		end

	state: NATURAL_64
			-- Internal generator state at the current position.
		note
			status: ghost, functional
			explicit: contracts
		require
			reads (Current)
		do
			Result := value
		end

feature {NONE} -- Implementation

	value: NATURAL_64
			-- Current random bit string.

	next_value: NATURAL_64
			-- Next random bit string.

	Random_bit_count: INTEGER = 48
			-- Number of random bits in `value' and `next_value'.

	Multiplier: NATURAL_64 = 0x5DEECE66D
			-- Multiplier used for generation.

	Increment: NATURAL_64 = 0xB
			-- Increment used for generation.

	initial_state (seed: NATURAL_64): NATURAL_64
			-- State associated with `seed'.
		note
			status: functional, static
		require
			reads ([])
		do
			Result := seed.bit_xor (Multiplier) & (({NATURAL_64} 1 |<< Random_bit_count) - 1)
		end

	random_bits (v: NATURAL_64; n: INTEGER): INTEGER
			-- Upper `n' random bits of `v'.
		note
			explicit: contracts
			status: functional, static
		require
			n_in_bounds: 1 <= n and n <= 32
			reads ([])
		do
			Result := (v |>> (Random_bit_count - n)).as_integer_32
		end

	next (v: NATURAL_64): NATURAL_64
			-- Next random bit string after `v'.
		note
			explicit: contracts
			status: functional, static
		require
			reads ([])
		do
			Result := (v * Multiplier + Increment) & (({NATURAL_64} 1 |<< Random_bit_count) - 1)
		end

	current_time_millis: NATURAL_64
			-- Milliseconds of current time.
		external
			"C inline use <time.h>, <sys/timeb.h>"
		alias
			"[
				struct timeb t;
				ftime(&t);
				return (unsigned long long int)time(NULL) * 1000 + t.millitm;
			]"
		end

invariant
	box_implementation: box = create {like box}.singleton (random_bits (value, 32))
	next_value_definition: next_value = next (value)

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
