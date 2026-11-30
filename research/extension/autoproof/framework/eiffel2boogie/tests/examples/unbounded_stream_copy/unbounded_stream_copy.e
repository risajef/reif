class
	UNBOUNDED_STREAM_COPY

feature -- Regression

	pipe_one_item (input: V_INPUT_STREAM [INTEGER]; output: V_OUTPUT_STREAM [INTEGER])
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
			one_input_item: input.remaining_input.count = 1
			one_output_slot: output.output_position = output.output_contents.count
		local
			expected: INTEGER
			position: INTEGER
		do
			expected := input.remaining_input.first
			position := output.output_position
			output.pipe (input)
			check correct_value: output.output_contents [position] = expected end
		ensure
			modify (input, output, output.subjects)
		end

end
