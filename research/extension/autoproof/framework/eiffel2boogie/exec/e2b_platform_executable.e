note
	description: "Boogie executable running as a separate process."

deferred class
	E2B_PLATFORM_EXECUTABLE

inherit

	E2B_EXECUTABLE
		redefine
			last_exit_code
		end

feature -- Access

	last_output: detachable STRING_32
			-- <Precursor>
		do
			if attached internal_last_output then
				Result := internal_last_output
			else
				if attached process as l_process and then not l_process.is_running then
					read_output
					Result := internal_last_output
				end
			end
		end

	last_models: detachable STRING_32
			-- <Precursor>
		do
			if attached internal_last_model then
				Result := internal_last_model
			else
				if attached process as l_process and then not l_process.is_running then
					read_models
					Result := internal_last_model
				end
			end
		end

	last_exit_code: INTEGER
			-- <Precursor>
		do
			if attached process as p and then p.launched and then p.has_exited then
				Result := p.exit_code
			end
		end

feature -- Status report

	is_running: BOOLEAN
			-- <Precursor>
		do
			if
				attached process as p and then
				p.is_running
			then
				p.wait_for_exit_with_timeout (1)
				Result := p.is_running
			end
		end

feature -- Basic operations

	run
			-- <Precursor>
		do
			if prepare_run then
				launch_boogie (True, Void)
			end
		end

	run_asynchronous
			-- <Precursor>
		do
			if prepare_run then
				launch_boogie (False, Void)
			end
		end

	run_with_random_seed (a_random_seed: INTEGER)
			-- <Precursor>
		do
			if prepare_run then
				launch_boogie (False, a_random_seed.out)
			end
		end

	cancel
			-- <Precursor>
		do
			if attached process as p and then p.is_running then
				p.terminate_tree
				p.wait_for_exit_with_timeout (1000)
			end
			process := Void
			internal_last_output := Void
			internal_last_model := Void
		end

feature {NONE} -- Implementation

	prepare_run: BOOLEAN
			-- Clear state from earlier runs and assemble the solver input.
		local
			l_model: RAW_FILE
			l_file: PLAIN_TEXT_FILE
			l_failed: BOOLEAN
		do
			if l_failed then
				if not attached internal_last_output then
					internal_last_output := "Unable to prepare the Boogie input or output files."
				end
			else
				process := Void
				internal_last_output := Void
				internal_last_model := Void
				create l_model.make_with_path (model_file_name)
				if l_model.exists then
					l_model.delete
				end
				generate_boogie_file
				create l_file.make_with_path (boogie_output_file_name)
				l_file.open_write
				l_file.close
				Result := True
			end
		rescue
			l_failed := True
			retry
		end

	internal_last_output: detachable STRING_32
			-- Last generated output.

	internal_last_model: detachable STRING_32
			-- Last generated counterexample model.

	boogie_file_name: PATH
			-- File name used to generate Boogie file.
		deferred
		end

	boogie_output_file_name: PATH
			-- File name used to generate Boogie file.
		deferred
		end

	model_file_name: PATH
		deferred
		end

	boogie_executable: READABLE_STRING_32
			-- Executable name to launch Boogie (including path if necessary).
		deferred
		ensure
			not Result.is_empty
		end

	process: detachable BASE_PROCESS
			-- Process running Boogie.

	generate_boogie_file
			-- Generate Boogie file from all inputs.
		local
			l_output_file: PLAIN_TEXT_FILE
			u: FILE_UTILITIES
		do
			u.create_directory_path (boogie_file_name.parent)
			create l_output_file.make_with_path (boogie_file_name)
			l_output_file.open_write
			append_header (l_output_file)
			input.file_contents.wipe_out
			across input.boogie_files as b loop
				append_file_content (l_output_file, b)
			end
			l_output_file.put_string ("// Custom content%N%N")
			across input.custom_content as c loop
				l_output_file.put_string (c)
			end
			l_output_file.close
		rescue
			if attached l_output_file and then l_output_file.is_open_write then
				l_output_file.close
			end
		end

	launch_boogie (a_wait_for_exit: BOOLEAN; a_random_seed: detachable STRING)
			-- Launch Boogie on the generated file.
		local
			l_arguments: LINKED_LIST [READABLE_STRING_32]
			l_process: BASE_PROCESS
			l_context: E2B_SHARED_CONTEXT
		do
			create l_context
			create l_arguments.make
			l_arguments.extend ({STRING_32} "/trace")
				-- AutoProof uses polymorphic heaps and mathematical models.
			l_arguments.extend ({STRING_32} "/typeEncoding:p")
			if l_context.options.is_enforcing_timeout then
				l_arguments.extend ({STRING_32} "/timeLimit:" + l_context.options.timeout.out)
			end
			l_arguments.extend ({STRING_32} "/errorLimit:0")
			l_arguments.extend ({STRING_32} "/mv:" + model_file_name.name)
			if attached a_random_seed then
				l_arguments.extend ({STRING_32} "/proverOpt:O:smt.random_seed=" + a_random_seed)
			end
			l_arguments.extend (boogie_file_name.name)

			l_process := (create {BASE_PROCESS_FACTORY}).process_launcher (boogie_executable, l_arguments,
				(create {EXECUTION_ENVIRONMENT}).current_working_path.name)
			process := l_process
			l_process.set_on_fail_launch_handler (agent handle_launch_failed (boogie_executable))
			l_process.enable_launch_in_new_process_group
			l_process.redirect_output_to_file (boogie_output_file_name.name)
			l_process.redirect_error_to_same_as_output
			l_process.launch
			if a_wait_for_exit and then l_process.launched then
				l_process.wait_for_exit
			end
		end

	handle_launch_failed (a_executable: READABLE_STRING_32)
			-- Preserve the launch failure for the result parser.
		do
			internal_last_output := messages.boogie_launch_failed (a_executable).to_string_32
		end

	append_header (a_file: PLAIN_TEXT_FILE)
			-- Append header to `a_file'.
		require
			writable: a_file.is_open_write
		local
			l_date_time: DATE_TIME
		do
			create l_date_time.make_now
			a_file.put_string ("// Automatically generated (")
			a_file.put_string (l_date_time.out)
			a_file.put_string (")%N%N")
		end

	append_file_content (a_file: PLAIN_TEXT_FILE; a_file_name: PATH)
			-- Append content of `a_file_name' to `a_file'.
		require
			writable: a_file.is_open_write
		local
			l_input_file: PLAIN_TEXT_FILE
			l_count: INTEGER
		do
			create l_input_file.make_with_path (a_file_name)
			l_input_file.open_read
			l_count := l_input_file.count
			a_file.put_string ("// File: ")
			a_file.put_string ({UTF_CONVERTER}.string_32_to_utf_8_string_8 (a_file_name.name))
			a_file.put_string ("%N%N")
			if l_count > 0 then
				l_input_file.read_stream (l_count)
				a_file.put_string (l_input_file.last_string)
				input.file_contents.force (l_input_file.last_string.twin, a_file_name)
			else
				input.file_contents.force ("", a_file_name)
			end
			l_input_file.close
			a_file.put_new_line
		rescue
			internal_last_output := {STRING_32} "Unable to include Boogie input: " + a_file_name.name
			if attached l_input_file and then l_input_file.is_open_read then
				l_input_file.close
			end
		end

feature {NONE} -- Output capture

	read_output
			-- Read generated output.
		local
			l_file: PLAIN_TEXT_FILE
		do
			create internal_last_output.make (1024)
			create l_file.make_with_path (boogie_output_file_name)
			l_file.open_read
			from
				l_file.start
			until
				l_file.after
			loop
				l_file.read_line
				internal_last_output.append (l_file.last_string)
				internal_last_output.append_character ('%N')
			end
			l_file.close
		end

	read_models
			-- Read counterexamples.
		local
			l_file: PLAIN_TEXT_FILE
		do
			create l_file.make_with_path (model_file_name)
			if l_file.access_exists then -- read model file
				l_file.open_read
				l_file.read_stream (l_file.count)
				create internal_last_model.make_from_string_general (l_file.last_string)
				l_file.close
			end
		end

note
	date: "$Date$"
	revision: "$Revision$"
	copyright:
		"Copyright (c) 2010-2015 ETH Zurich",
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
