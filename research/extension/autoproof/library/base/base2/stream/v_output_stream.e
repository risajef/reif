note
	description: "Streams where values can be output one by one."
	author: "Nadia Polikarpova"
	revised_by: "Alexander Kogtenkov"
	model: off_
	manual_inv: true
	false_guards: true

deferred class
	V_OUTPUT_STREAM [G]

feature -- Status report

	off: BOOLEAN
			-- Is current position off scope?
		deferred
		ensure
			defintion: Result = off_
		end

feature -- Replacement

	output (v: G)
			-- Put `v' into the stream and move to the next position.
		require
			not_off: not off
			subjects_wrapped: ∀ s: subjects ¦
					s.is_wrapped and
					∀ o: s.observers ¦ o /= Current implies o.is_open
		deferred
		ensure
			subjects_wrapped: ∀ s: subjects ¦
					s.is_wrapped and
					∀ o: s.observers ¦ o /= Current implies o.is_open
			position_advanced: has_output_positions implies output_position = old output_position + 1
			value_written: has_output_positions implies output_contents = old (output_contents.replaced_at (output_position, v))
			modify_model ("off_", Current)
			modify (subjects)
		end

	pipe (input: V_INPUT_STREAM [G])
			-- Copy values from `input' until either `Current' or `input' is `off'.
		note
			status: nonvariant
		require
			input_wrapped: input.is_wrapped
			input_not_current: input /= Current
			subjects_wrapped: ∀ s: subjects ¦
					s.is_wrapped and
					∀ o: s.observers ¦ o /= Current implies o.is_open
			input_subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
		local
			v: G
		do
			check inv_only ("position_in_scope") end
			check input.inv_only ("finite_current_item", "finite_off") end
			if not (off or input.off) then
				from
				invariant
					is_wrapped and input.is_wrapped
					inv and input.inv
					subjects ~ subjects.old_
					has_output_positions implies output_position >= output_position.old_
					has_output_positions implies output_contents.count = output_contents.old_.count
					has_output_positions and output_position > output_position.old_ implies
						1 <= output_position.old_ and then output_position - 1 <= output_contents.count
					has_output_positions implies
						(∀ j: 1 |..| output_contents.count ¦
							(j < output_position.old_ or j >= output_position) implies output_contents [j] = output_contents.old_ [j])
					has_output_positions and input.has_finite_input and not subjects [input] implies
						output_position - output_position.old_ <= input.remaining_input.old_.count and then
						input.remaining_input = input.remaining_input.old_.without_prefix (output_position - output_position.old_)
					has_output_positions and output_position > output_position.old_ and input.has_finite_input and not subjects [input] implies
						(∀ j: output_position.old_ |..| (output_position - 1) ¦
							output_contents [j] = input.remaining_input.old_ [j - output_position.old_ + 1])
					subjects_wrapped: ∀ s: subjects ¦
							s.is_wrapped and
							∀ o: s.observers ¦ o /= Current implies o.is_open
					decreases ([])
				until
					off or input.off
				loop
					v := input.item
					check has_output_positions implies output_contents.domain [output_position] end
					check has_output_positions and input.has_finite_input and not subjects [input] implies
						output_position - output_position.old_ < input.remaining_input.old_.count and then
						v = input.remaining_input.old_ [output_position - output_position.old_ + 1]
					end
					output (v)
					input.forth
				end
			end
		ensure
			off_effect: off_ or input.box.is_empty
			progress: has_output_positions implies output_position >= old output_position
			output_size_preserved: has_output_positions implies output_contents.count = old output_contents.count
			other_positions_preserved: has_output_positions implies
				(∀ j: 1 |..| output_contents.count ¦
					(j < old output_position or j >= output_position) implies output_contents [j] = (old output_contents) [j])
			copied_values: has_output_positions and output_position > old output_position and
				input.has_finite_input and not old subjects [input] implies
				(∀ j: old output_position |..| (output_position - 1) ¦
					output_contents [j] = (old input.remaining_input) [j - old output_position + 1])
			input_advanced: has_output_positions and input.has_finite_input and not old subjects [input] implies
				input.remaining_input = (old input.remaining_input).without_prefix (output_position - old output_position)
			modify (if off_ or input.box.is_empty then
				create {MML_SET [ANY]}
			else
				subjects & Current
			end)
			modify_model ("box", if off_ or input.box.is_empty then
				create {MML_SET [V_INPUT_STREAM [G]]}
			else
				create {MML_SET [V_INPUT_STREAM [G]]}.singleton (input)
			end)
		end

	pipe_n (input: V_INPUT_STREAM [G]; n: INTEGER)
			-- Copy `n' elements from `input'; stop if either `Current' or `input' is `off'.
		note
			status: nonvariant
		require
			input_exists: input.is_wrapped
			input_not_current: input /= Current
			n_non_negative: n >= 0
			subjects_wrapped: ∀ s: subjects ¦
					s.is_wrapped and
					∀ o: s.observers ¦ o /= Current implies o.is_open
			input_subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
		local
			i: INTEGER
			v: G
		do
			check inv_only ("position_in_scope") end
			check input.inv_only ("finite_current_item", "finite_off") end
			if n > 0 and then not (off or input.off) then
				from
				invariant
					0 <= i and i <= n
					is_wrapped and input.is_wrapped
					inv and input.inv
					subjects ~ subjects.old_
					has_output_positions implies output_position = output_position.old_ + i
					has_output_positions implies output_contents.count = output_contents.old_.count
					has_output_positions and i > 0 implies
						1 <= output_position.old_ and then output_position - 1 <= output_contents.count
					has_output_positions implies
						(∀ j: 1 |..| output_contents.count ¦
							(j < output_position.old_ or j >= output_position) implies output_contents [j] = output_contents.old_ [j])
					input.has_finite_input and not subjects [input] implies
						i <= input.remaining_input.old_.count and then
						input.remaining_input = input.remaining_input.old_.without_prefix (i)
					has_output_positions and i > 0 and input.has_finite_input and not subjects [input] implies
						(∀ j: output_position.old_ |..| (output_position - 1) ¦
							output_contents [j] = input.remaining_input.old_ [j - output_position.old_ + 1])
					subjects_wrapped: ∀ s: subjects ¦
							s.is_wrapped and
							∀ o: s.observers ¦ o /= Current implies o.is_open
				until
					i = n or off or input.off
				loop
					v := input.item
					check has_output_positions implies output_contents.domain [output_position] end
					check input.has_finite_input and not subjects [input] implies
						i < input.remaining_input.old_.count and then v = input.remaining_input.old_ [i + 1]
					end
					output (v)
					input.forth
					i := i + 1
				variant
					n - i
				end
			end
		ensure
			transferred_count: has_output_positions implies 0 <= output_position - old output_position and output_position - old output_position <= n
			stopping_reason: has_output_positions implies output_position - old output_position = n or off_ or input.box.is_empty
			output_size_preserved: has_output_positions implies output_contents.count = old output_contents.count
			other_positions_preserved: has_output_positions implies
				(∀ j: 1 |..| output_contents.count ¦
					(j < old output_position or j >= output_position) implies output_contents [j] = (old output_contents) [j])
			copied_values: has_output_positions and output_position > old output_position and
				input.has_finite_input and not old subjects [input] implies
				(∀ j: old output_position |..| (output_position - 1) ¦
					output_contents [j] = (old input.remaining_input) [j - old output_position + 1])
			input_advanced: has_output_positions and input.has_finite_input and not old subjects [input] implies
				input.remaining_input = (old input.remaining_input).without_prefix (output_position - old output_position)
			modify (if n = 0 or off_ or input.box.is_empty then
				create {MML_SET [ANY]}
			else
				subjects & Current
			end)
			modify_model ("box", if n = 0 or off_ or input.box.is_empty then
				create {MML_SET [V_INPUT_STREAM [G]]}
			else
				create {MML_SET [V_INPUT_STREAM [G]]}.singleton (input)
			end)
		end

feature -- Specification

	has_output_positions: BOOLEAN
			-- Does `output_contents' describe a sequence of writable positions?
			-- Descendants with a positional model can enable it.
		note
			status: ghost
			explicit: contracts
		require
			reads ([])
		do
			Result := False
		end

	output_contents: MML_SEQUENCE [G]
			-- Values at the writable positions, when `has_output_positions'.
		note
			status: ghost
			explicit: contracts
		require
			reads (Current)
		do
			Result := {MML_SEQUENCE [G]}.empty_sequence
		end

	output_position: INTEGER
			-- Current position, when `has_output_positions'.
		note
			status: ghost
			explicit: contracts
		require
			reads (Current)
		do
			Result := 0
		end

	off_: BOOLEAN
		note
			status: ghost
		attribute
		end

invariant
	position_in_scope: has_output_positions implies (off_ = not output_contents.domain [output_position])
	subjects_contraint: not subjects [Current]
	no_observers: observers ~ create {MML_SET [ANY]}

note
	copyright: "Copyright (c) 1984-2021, Eiffel Software and others"
	license: "Eiffel Forum License v2 (see http://www.eiffel.com/licensing/forum.txt)"
	source: "[
			Eiffel Software
			5949 Hollister Ave., Goleta, CA 93117 USA
			Telephone 805-685-1006, Fax 805-685-6869
			Website http://www.eiffel.com
			Customer support http://support.eiffel.com
		]"

end
