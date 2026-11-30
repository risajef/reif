class
	STREAM_COPY_NO_OP

feature -- Regression

	zero_limit (input: V_INPUT_STREAM [INTEGER]; output: V_OUTPUT_STREAM [INTEGER])
		note
			explicit: wrapping
		require
			input_wrapped: input.is_wrapped
			output_wrapped: output.is_wrapped
			distinct_streams: input /= output
			input_subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
			output_subjects_wrapped: ∀ s: output.subjects ¦ s.is_wrapped and
				∀ o: s.observers ¦ o /= output implies o.is_open
		do
			output.pipe_n (input, 0)
		ensure
			modify ([])
		end

	exhausted_output (input: V_INPUT_STREAM [INTEGER]; output: V_OUTPUT_STREAM [INTEGER])
		note
			explicit: wrapping
		require
			input_wrapped: input.is_wrapped
			output_wrapped: output.is_wrapped
			distinct_streams: input /= output
			input_subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
			output_subjects_wrapped: ∀ s: output.subjects ¦ s.is_wrapped and
				∀ o: s.observers ¦ o /= output implies o.is_open
			off_output: output.off_
		do
			output.pipe (input)
		ensure
			modify ([])
		end

	exhausted_input (input: V_INPUT_STREAM [INTEGER]; output: V_OUTPUT_STREAM [INTEGER])
		note
			explicit: wrapping
		require
			input_wrapped: input.is_wrapped
			output_wrapped: output.is_wrapped
			distinct_streams: input /= output
			input_subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
			output_subjects_wrapped: ∀ s: output.subjects ¦ s.is_wrapped and
				∀ o: s.observers ¦ o /= output implies o.is_open
			off_input: input.box.is_empty
		do
			output.pipe (input)
		ensure
			modify ([])
		end

end
