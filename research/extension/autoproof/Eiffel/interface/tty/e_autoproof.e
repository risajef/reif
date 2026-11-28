note
	description: "A command to invoke of AutoProof."

class
	E_AUTOPROOF

inherit
	E_CMD
		redefine
			executable
		end

	SHARED_LOCALE
	SHARED_WORKBENCH
	E2B_SHARED_CONTEXT

create
	make

feature {NONE} -- Creation

	make (a_get_output_window: FUNCTION [OUTPUT_WINDOW])
			-- Initialize the command.
		do
			get_output_window := a_get_output_window

			create features.make (0)
			create classes.make (1)
			create groups.make (0)
		end

feature -- Status report

	executable: BOOLEAN
			-- <Precursor>
		do
			Result := not autoproof.is_running
		end

	is_html: BOOLEAN
			-- Is HTML output requested?

	is_measured: BOOLEAN
			-- Is time measurement requested?

feature {NONE} -- Status report

	has_failed: BOOLEAN
			-- Has verification failed?

feature -- Status setting

	set_html (v: BOOLEAN)
			-- Set `is_html` to `v`.
		do
			is_html := v
		ensure
			is_html = v
		end

	set_measured (v: BOOLEAN)
			-- Set `is_measured` to `v`.
		do
			is_measured := v
		ensure
			is_measured = v
		end

feature {NONE} -- Access

	features: ARRAYED_LIST [TUPLE [feature_name: READABLE_STRING_32; class_name: READABLE_STRING_32]]
			-- A list of features to verify.

	classes: ARRAYED_LIST [READABLE_STRING_32]
			-- A list of classes to verify.

	groups: ARRAYED_LIST [READABLE_STRING_32]
			-- A list of groups to verify.

	is_cluster_collection_requested: BOOLEAN
			-- Is verification of all clusters of the target requested?

	is_override_collection_requested: BOOLEAN
			-- Is verification of all overrides of the target requested?

feature -- Modification

	add_feature (f, c: READABLE_STRING_32)
			-- Add a feature of name `f` in the class of name `c`
		do
			features.extend (f, c)
		ensure
			features.has (f, c)
		end

	add_class (c: READABLE_STRING_32)
			-- Add a class of name `c` to the list of classes to verify.
		do
			classes.extend (c)
		ensure
			classes.has (c)
		end

	add_group (g: READABLE_STRING_32)
			-- Add a group of name `g` to the list of groups to verify.
		do
			groups.extend (g)
		ensure
			groups.has (g)
		end

	add_cluster_collection
			-- Add all clusters of the target to the list of clusters to verify.
		do
			is_cluster_collection_requested := True
		ensure
			is_cluster_collection_requested
		end

	add_override_collection
			-- Add all overrides of the target to the list of clusters to verify.
		do
			is_override_collection_requested := True
		ensure
			is_override_collection_requested
		end

feature -- Execution

	execute
			-- <Precursor>
		do
			set_up
			main_execute
			tear_down
		end

	main_execute
		local
			l_classes: like {UNIVERSE_I}.compiled_classes_with_name
			has_error: BOOLEAN
			html_writer: E2B_HTML_OUTPUT
			time: DATE_TIME
			duration: DATE_TIME_DURATION
		do
			if attached workbench.universe as l_universe then
					-- Add features if possible.
				⟳ feature_and_class_name: features ¦
					l_classes := l_universe.compiled_classes_with_name ({UTF_CONVERTER}.string_32_to_utf_8_string_8 (feature_and_class_name.class_name))
					if l_classes.is_empty then
						has_error := True
						output_window.add (locale.formatted_string (locale.translation_in_context ("Class `$1` is not found or not compiled.", "command.autoproof"), feature_and_class_name.class_name))
						output_window.add_new_line
					else
						⟳ l_class: l_classes ¦
							if attached l_class.compiled_class.feature_named_32 (feature_and_class_name.feature_name) as l_feature then
								autoproof.add_feature_of_class (create {E2B_FEATURE_I}.make (l_feature), create {E2B_CLASS_C}.make (l_class.compiled_class))
							else
								has_error := True
								output_window.add (locale.formatted_string (locale.translation_in_context ("Feature `$1` is not found in class `$2`.", "command.autoproof"), feature_and_class_name.feature_name, feature_and_class_name.class_name))
								output_window.add_new_line
							end
						⟲
					end
				⟲
					-- Add classes if possible.
				⟳ l_single_class: classes ¦
					l_classes := l_universe.compiled_classes_with_name ({UTF_CONVERTER}.string_32_to_utf_8_string_8 (l_single_class))
					if l_classes.is_empty then
						has_error := True
						output_window.add (locale.formatted_string (locale.translation_in_context ("Class `$1` is not found or not compiled.", "command.autoproof"), l_single_class))
						output_window.add_new_line
					else
						⟳ l_class: l_classes ¦ autoproof.add_class (create {E2B_CLASS_C}.make (l_class.compiled_class)) ⟲
					end
				⟲
					-- Add groups if possible.
				⟳ l_group_name: groups ¦
					if attached l_universe.cluster_of_name (l_group_name) as l_group then
						autoproof.add_group (l_group)
					else
						has_error := True
						output_window.add (locale.formatted_string (locale.translation_in_context ("Group `$1` is not in the system.", "command.autoproof"), l_group_name))
						output_window.add_new_line
					end
				⟲
				if attached l_universe.target as l_target then
					if is_cluster_collection_requested then
						⟳ l_cluster: l_target.clusters ¦ autoproof.add_group (l_cluster) ⟲
					end
					if is_override_collection_requested then
						⟳ l_override: l_target.overrides ¦ autoproof.add_group (l_override) ⟲
					end
				end
			else
				has_error := True
				output_window.add (locale.translation_in_context ("The project is not compiled.", "command.autoproof"))
				output_window.add_new_line
			end
			if not has_error then
					-- Register output procedures.
				if is_html then
					create html_writer
					html_writer.print_header
					autoproof.add_notification (agent html_writer.print_verification_result)
				else
					autoproof.add_notification (agent print_result)
				end
				autoproof.add_notification (agent record_status)

				if is_measured then
					create time.make_now_utc
				end
					-- Verify selected classes.
				if options.is_bulk_verification_enabled then
					autoproof.verify
				else
					autoproof.verify_forked
				end

				if attached time then
					duration := (create {DATE_TIME}.make_now_utc).relative_duration (time)
				end

				if attached html_writer then
					html_writer.print_footer
				end

				if attached duration then
					output_window.add
						(if attached html_writer then "<p>Total time: " else "Total time: " end +
						time_format.formatted (duration.fine_seconds_count) +
						if is_html then "s</p>" else "s%N" end)
				end
			end
		end

	set_up
		do
			has_failed := False
			autoproof.reset
		end

	tear_down
		do
			features.wipe_out
			classes.wipe_out
			groups.wipe_out
			is_cluster_collection_requested := False
			is_override_collection_requested := False
			workbench.error_handler.checksum
		end

	record_status (r: E2B_RESULT)
			-- Record verification status of `r`.
		do
			if not r.is_verification_successful and then not has_failed then
					-- Avoid duplicate verification failure reports.
				has_failed := True
				workbench.error_handler.insert_error (create {AP_VERIFICATION_FAILURE}.make)
			end
		end

feature -- Output

	get_output_window: FUNCTION [OUTPUT_WINDOW]

	output_window: OUTPUT_WINDOW
			-- Output sink.
		once
			Result := get_output_window.item
		end

feature {NONE} -- Output

	print_result (a_result: E2B_RESULT)
			-- Print results to output.
		do
			across a_result.verification_results as i loop
				output_window.add ("======================================%N")
				if attached {E2B_SUCCESSFUL_VERIFICATION} i as l_success then
					print_successful_verification (l_success)
				elseif attached {E2B_FAILED_VERIFICATION} i as l_failure then
					print_failed_verification (l_failure)
				elseif attached {E2B_AUTOPROOF_ERROR} i as l_error then
					print_error (l_error)
				else
					check False end
				end
			end
		end

	print_successful_verification (a_success: E2B_SUCCESSFUL_VERIFICATION)
			-- Print successful verification information.
		local
			time_string: STRING
		do
			print_feature_information (a_success)
			if options.is_print_time then
				time_string := " (" + time_format.formatted (a_success.time) + "s)"
			else
				time_string := ""
			end
			if a_success.original_errors = Void or else a_success.original_errors.is_empty then
				output_window.add ("Successfully verified" + time_string + ".%N")
			else
					-- Two-step verification result
				output_window.add ("Successfully verified after inlining" + time_string + ".%N")
				output_window.add ("Original errors:%N")
				across a_success.original_errors as i loop
					if @ i.cursor_index = 1 then
						output_window.add_new_line
					else
						output_window.add ("--------------------------------------%N")
					end
					i.multi_line_message (output_window)
					output_window.add_new_line
				end
			end
		end

	print_failed_verification (a_failure: E2B_FAILED_VERIFICATION)
			-- Print failed verifcation information.
		local
			time_string: STRING
		do
			print_feature_information (a_failure)
			if options.is_print_time then
				time_string := " (" + time_format.formatted (a_failure.time) + "s)"
			else
				time_string := ""
			end
			output_window.add ("Verification failed" + time_string + ".%N")
			if attached {E2B_INCONCLUSIVE_RESULT} a_failure then
				a_failure.single_line_message (output_window)
				output_window.add_new_line
			end
			across a_failure.errors as i loop
				if @ i.cursor_index = 1 then
					output_window.add_new_line
				else
					output_window.add ("--------------------------------------%N")
				end
				if i.context_line_number > 0 then
					output_window.add ("Line: " + i.context_line_number.out + ". ")
				end
				i.multi_line_message (output_window)
				output_window.add_new_line
			end
		end

	print_error (a_error: E2B_AUTOPROOF_ERROR)
			-- Print failed verifcation information.
		do
			print_feature_information (a_error)
			output_window.add ("AutoProof error.%N")
			if a_error.context_line_number > 0 then
				output_window.add ("Line: " + a_error.context_line_number.out + ". ")
			end
			output_window.add (a_error.type + ": ")
			a_error.single_line_message (output_window)
			output_window.add_new_line
		end

	print_feature_information (a_proc: E2B_VERIFICATION_RESULT)
			-- Print feature information.
		do
			if attached a_proc.context_class then
				output_window.add_class (a_proc.context_class.original_class)
			end
			if attached a_proc.context_feature then
				output_window.add (".")
				output_window.add_feature (a_proc.context_feature.e_feature, a_proc.context_feature.feature_name_32)
			end
			if attached a_proc.verification_context then
				output_window.add (" (")
				output_window.add (a_proc.verification_context)
				output_window.add (")")
			end
			output_window.add_new_line
		end

	time_format: FORMAT_DOUBLE
			-- Format for verfication times.
		once
			create Result.make (4, 3)
		end

feature -- Verification engine

	autoproof: E2B_AUTOPROOF
			-- Shared autoproof instance.
		once
			create Result.make
		end

note
	date: "$Date$"
	revision: "$Revision$"
	copyright: "Copyright (c) 2021-2022 Schaffhausen Institute of Technology"
	author: "Alexander Kogtenkov"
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
