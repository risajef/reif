class
	FINITE_STREAM_CONTRACTS

feature -- Regressions

	search_finds_first_match (input: V_INPUT_STREAM [INTEGER])
		note
			explicit: wrapping
		require
			input_wrapped: input.is_wrapped
			subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
			finite_input: input.has_finite_input
			on_item: not input.box.is_empty
			three_items: input.remaining_input.count = 3
			miss: input.remaining_input [1] = 1
			first_match: input.remaining_input [2] = 2
			second_match: input.remaining_input [3] = 2
		do
			input.search (2)
			check
				stopped_at_first_match: input.remaining_input.count = 2
			end
		ensure
			modify (input)
		end

	copy_one_item (input: V_INPUT_STREAM [INTEGER]; output: V_OUTPUT_STREAM [INTEGER])
		note
			explicit: wrapping
		require
			input_wrapped: input.is_wrapped
			output_wrapped: output.is_wrapped
			distinct_streams: input /= output
			input_not_subject: not output.subjects [input]
			input_subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
			output_subjects_wrapped: ∀ s: output.subjects ¦ s.is_wrapped and
				∀ o: s.observers ¦ o /= output implies o.is_open
			finite_input: input.has_finite_input
			positional_output: output.has_output_positions
			input_on_item: not input.box.is_empty
			output_on_item: not output.off_
		local
			source, destination: MML_SEQUENCE [INTEGER]
			position: INTEGER
		do
			check input.inv_only ("finite_current_item") end
			check output.inv_only ("position_in_scope") end
			source := input.remaining_input
			destination := output.output_contents
			position := output.output_position
			output.pipe_n (input, 1)
			check
				input_consumed: input.remaining_input = source.but_first
				output_advanced: output.output_position = position + 1
				value_copied: output.output_contents = destination.replaced_at (position, source.first)
			end
		ensure
			modify (input, output, output.subjects)
		end

end
