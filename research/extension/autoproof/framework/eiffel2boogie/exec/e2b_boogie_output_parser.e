class
	E2B_BOOGIE_OUTPUT_PARSER

create
	make

feature {NONE} -- Initialization

	make
			-- Initialize output parser.
		do
		end

feature -- Access

	last_result: E2B_BOOGIE_RESULT
			-- Last Boogie result.

feature -- Basic operations

	parse (a_boogie_output: STRING_32; a_boogie_models: STRING_32)
			-- Parse Boogie output and create result.
		local
			l_line: STRING
		do
				-- Reset state
			create last_result.make
			input_lines := Void
			current_procedure_result := Void
			current_procedure_error := Void
			models := Void
			current_model_index := 0

				-- Get a list of models
			if attached a_boogie_models and then not a_boogie_models.is_empty then
			    models := split_models (a_boogie_models)
			end
				-- Parse output
			across a_boogie_output.split ('%N') as l loop
				l_line := l.to_string_8
				l_line.right_adjust
				if not (l_line.is_empty or l_line.starts_with ("//")) then
					parse_line (l_line)
				end
			end

			check_completion (a_boogie_output)
		end

feature {NONE} -- Implementation

	input_lines: LIST [STRING]
			-- Input to Boogie verifier as list of lines.

	models: ARRAY [IMMUTABLE_STRING_32]
			-- A list of models.

	current_procedure_result: E2B_BOOGIE_PROCEDURE_RESULT
			-- Info of currently processed procedure result.

	current_procedure_error: E2B_BOOGIE_PROCEDURE_ERROR
			-- Info of currenlty processed procedure error.

	current_model_index: INTEGER
			-- Index of currently processed model.

	parse_line (a_line: STRING)
			-- Parse individual line.
		local
			l_line: INTEGER
			l_outcome: STRING
		do
			if version_regexp.matches (a_line) then
					-- version: version_regexp.captured_substring (1)
				last_result.set_boogie_version (version_regexp.captured_substring (1))

			elseif parsing_regexp.matches (a_line) then
					-- boogie file name: parsing_regexp.captured_substring (1)
				fill_boogie_input_lines (create {PATH}.make_from_string (parsing_regexp.captured_substring (1)))
				last_result.set_input_text (input_lines)

			elseif finished_regexp.matches (a_line) then
				last_result.set_completion_counts (
					finished_regexp.captured_substring (1).to_integer,
					finished_regexp.captured_substring (2).to_integer,
					summary_count (3) + summary_count (4) + summary_count (5) + summary_count (6))

			elseif verifying_regexp.matches (a_line) then
				if attached current_procedure_result as previous and then not previous.is_error then
					last_result.boogie_errors.extend ("Missing Boogie result for " + previous.name + ".")
				end
				current_procedure_error := Void
				create current_procedure_result.make (verifying_regexp.captured_substring (1), last_result)

			elseif verified_regexp.matches (a_line) then
				if attached current_procedure_result as l_procedure and then not l_procedure.is_error then
					l_outcome := verified_regexp.captured_substring (3)
					if l_outcome ~ "verified" then
						l_procedure.set_successful
					elseif l_outcome.starts_with ("error") then
						l_procedure.set_error
					else
						l_procedure.set_inconclusive
					end
					if attached verified_regexp.captured_substring (1) as t then
						t.replace_substring_all (",", ".")
						if t.is_real_32 then
							l_procedure.set_time (t.to_real_32)
						end
					end
					last_result.procedure_results.extend (l_procedure)
					if not l_procedure.is_error then
						current_procedure_result := Void
					end
				else
					last_result.boogie_errors.extend ("Boogie reported an outcome without a matching procedure: " + a_line)
				end

			elseif boogie_error_regexp.matches (a_line) then
					-- file: boogie_error_regexp.captured_substring (1)
					-- line: boogie_error_regexp.captured_substring (2).to_integer
					-- column: boogie_error_regexp.captured_substring (3).to_integer
					-- error message: boogie_error_regexp.captured_substring (4)

				record_error (boogie_error_regexp.captured_substring (2).to_integer,
					boogie_error_regexp.captured_substring (4), a_line)

			elseif error_regexp.matches (a_line) then
				record_error (error_regexp.captured_substring (2).to_integer,
					error_regexp.captured_substring (5), a_line)

			elseif related_regexp.matches (a_line) then
					-- file: related_regexp.captured_substring (1)
					-- line: related_regexp.captured_substring (2).to_integer
					-- column: related_regexp.captured_substring (3).to_integer
					-- message: related_regexp.captured_substring (4)
				l_line := related_regexp.captured_substring (2).to_integer
				if attached current_procedure_error as l_error and then
					attached input_lines as l_lines and then l_lines.valid_index (l_line)
				then
					l_error.set_related_line (l_line, l_lines [l_line])
				end
				current_procedure_error := Void
			end
		end

	record_error (a_line: INTEGER; a_message, a_diagnostic: STRING)
			-- Record a procedure diagnostic if its source is available.
		local
			l_error: E2B_BOOGIE_PROCEDURE_ERROR
		do
			if attached current_procedure_result as l_procedure and then l_procedure.is_error and then
				attached input_lines as l_lines and then l_lines.valid_index (a_line)
			then
				create l_error.make (a_message)
				l_error.set_line (a_line, l_lines [a_line])
				current_model_index := current_model_index + 1
				if attached models as l_models and then l_models.valid_index (current_model_index) then
					l_error.set_counterexample (create {E2B_BOOGIE_COUNTEREXAMPLE}.make (l_models [current_model_index]))
				end
				l_procedure.errors.extend (l_error)
				if l_error.has_related_location then
					current_procedure_error := l_error
				else
					current_procedure_error := Void
				end
			else
				last_result.boogie_errors.extend (a_diagnostic)
			end
		end

	fill_boogie_input_lines (a_filename: PATH)
			-- Fill `input_lines' with file `a_filename'.
		local
			l_file: PLAIN_TEXT_FILE
		do
			create l_file.make_with_path (a_filename)
			create {ARRAYED_LIST [STRING]} input_lines.make (10_000)
			if l_file.exists and then l_file.is_readable then
				from
					l_file.open_read
				until
					l_file.end_of_file
				loop
					l_file.read_line
					input_lines.extend (l_file.last_string.twin)
				end
				l_file.close
			end
		end

	check_completion (a_output: STRING_32)
			-- Detect missing or incomplete trace records.
		local
			l_verified, l_failed, l_inconclusive: INTEGER
		do
			across last_result.procedure_results as r loop
				if r.is_successful then
					l_verified := l_verified + 1
				elseif r.is_inconclusive then
					l_inconclusive := l_inconclusive + 1
				else
					l_failed := l_failed + r.errors.count
				end
			end
			if last_result.boogie_errors.is_empty then
				if not last_result.has_completion_summary then
					last_result.boogie_errors.extend
						({UTF_CONVERTER}.string_32_to_utf_8_string_8 ({STRING_32} "Boogie did not report completion.%N" + a_output))
				elseif l_verified /= last_result.verified_count or else
					l_failed /= last_result.error_count or else
					(attached current_procedure_result as p and then not p.is_error) or else
					l_inconclusive /= last_result.inconclusive_count
				then
					last_result.boogie_errors.extend ("Boogie trace does not match its completion summary.")
				end
			end
		end

	summary_count (a_index: INTEGER): INTEGER
			-- Value of optional summary counter `a_index', or zero.
		do
			if a_index < finished_regexp.match_count and then
				attached finished_regexp.captured_substring (a_index) as t and then t.is_integer
			then
				Result := t.to_integer
			end
		end

feature {E2B_VERIFY_TO_OPTIMIZE_INTEGER_ITERATION_TASK} -- Models

	split_models (model_file_content: STRING_32): ARRAY [IMMUTABLE_STRING_32]
			-- Split the content of the input .model file into a list of models
		require
		 	model_not_empty: not model_file_content.is_empty
		local
			i, end_of_model: INTEGER
			model: STRING_32
			end_model: STRING_32
		do
			end_model := "*** END_MODEL"
			create Result.make_empty
			from
				i := 1
				create model.make_empty
			until
				i > model_file_content.count
			loop
				end_of_model := model_file_content.substring_index (end_model, i)
				if end_of_model /= 0 then
					end_of_model := end_of_model + end_model.count - 1
					model.copy (model_file_content.substring (i, end_of_model))
					model.adjust
					model.append_character ('%N')
					Result.force (model, Result.count + 1)
					i := end_of_model + 1
				else
					i := model_file_content.count + 1
				end
			end
		end

feature {NONE} -- Regular expressions

	version_regexp: RX_PCRE_REGULAR_EXPRESSION
			-- Regular expression for version information line.
		once
			create Result.make
			Result.compile ("^Boogie program verifier version ([^,]*).*$")
		end

	parsing_regexp: RX_PCRE_REGULAR_EXPRESSION
			-- Regular expression for parsing line
		once
			create Result.make
			Result.compile ("^Parsing (.*)$")
		end

	finished_regexp: RX_PCRE_REGULAR_EXPRESSION
			-- Regular expression for finished line.
		once
			create Result.make
			Result.compile ("^Boogie program verifier finished with ([0-9]+) verified, ([0-9]+) errors?(?:, ([0-9]+) inconclusives?)?(?:, ([0-9]+) time outs?)?(?:, ([0-9]+) out of memory)?(?:, ([0-9]+) out of resource)?$")
		end

	verifying_regexp: RX_PCRE_REGULAR_EXPRESSION
			-- Regular expression for verifying section.
		once
			create Result.make
			Result.compile ("^Verifying\s+([\w.$#\^]+)\s+.*$")
		end

	verified_regexp: RX_PCRE_REGULAR_EXPRESSION
			-- Regular expression for verified information line.
		once
			create Result.make
			Result.compile ("^\s*\[([0-9.,]*) s, (solver resource count: [0-9]+, )?[0-9]+ proof obligations?\]\s*(verified|errors?|inconclusive|timed out|out of memory|out of resource)\s*$")
		end

	boogie_error_regexp: RX_PCRE_REGULAR_EXPRESSION
			-- Regular expression for error line.
		once
			create Result.make
			Result.compile ("^(.*)\(([0-9]*),([0-9]*)\): [Ee]rror: (.*)$")
		end

	error_regexp: RX_PCRE_REGULAR_EXPRESSION
			-- Regular expression for error line.
		once
			create Result.make
			Result.compile ("^(.*)\(([0-9]*),([0-9]*)\): Error (.*): (.*)$")
		end

	related_regexp: RX_PCRE_REGULAR_EXPRESSION
			-- Regular expression for related information line.
		once
			create Result.make
			Result.compile ("^(.*)\(([0-9]*),([0-9]*)\): Related location: (.*)$")
		end

note
	date: "$Date$"
	revision: "$Revision$"
	copyright:
		"Copyright (c) 2013-2014 ETH Zurich",
		"Copyright (c) 2018-2019 Politecnico di Milano",
		"Copyright (c) 2021-2022 Schaffhausen Institute of Technology"
	author: "Julian Tschannen", "Nadia Polikarpova", "Alexander Kogtenkov"
	license: "GNU General Public License"
	license_name: "GPL"
	EIS: "name=GPL", "src=https://www.gnu.org/licenses/gpl.html", "tag=license"
	copying: "[
		This program is free software; you can redistribute it and/or modify it under the terms of
		the GNU General Public License as published by the Free Software Foundation; either version 1,
		or (at your option) any later version.

		This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
		without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
		See the GNU General Public License for more details.

		You should have received a copy of the GNU General Public License along with this program.
		If not, see <https://www.gnu.org/licenses/>.
	]"

end
