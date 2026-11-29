note
	description: "AutoProof command-line option extension service."

class
	AP_COMMAND_LINE_OPTION_EXTENSION

inherit
	COMMAND_LINE_OPTION_EXTENSION_S
	DISPOSABLE_SAFE
	CONF_KEY_VALUE_PARSER [E2B_OPTIONS]
	SHARED_LOCALE

create
	make

feature
	make (a_get_output_window: FUNCTION [OUTPUT_WINDOW])
			-- `a_output_window`: usually `{ES}.command_line_io.output_window`
		do
			create autoproof_command.make (a_get_output_window)
		end

feature {NONE} -- Access

	autoproof_command: EWB_BOOGIE_VERIFICATION
			-- Command to launch AutoProof.

feature {NONE} -- Clean up

	safe_dispose (a_explicit: BOOLEAN)
			-- <Precursor>
		do
		end

feature -- Access

	argument_count (o: READABLE_STRING_32): like unknown_option
			-- The number of arguments for the option `o` or
			-- `unknown_option` if the option is not recognized.
		do
			Result :=
				if help.has (o) then
					all_arguments
				else
					unknown_option
				end
		end

	help: STRING_TABLE [READABLE_STRING_32]
			-- Help messages indexed by option names.
		once
			create Result.make (3)
			Result [name_autoproof] := "verify specified components by AutoProof (takes the remaining arguments)"
			Result [name_verify] := Result [name_autoproof]
			Result [name_boogie] := "verify specified components and report proof failures in the output (takes the remaining arguments)"
		end

	command (o: READABLE_STRING_32; a: LIST [READABLE_STRING_32]): detachable E_CMD
			-- Register `a` with the same verifier for each command spelling.
		local
			argument: READABLE_STRING_32
			legacy_value: detachable READABLE_STRING_32
		do
			error := Void
			if o /~ name_boogie then
				autoproof_command.enable_failure_status
			end
			from a.start until a.after or attached error loop
				argument := a.item
				a.forth
				if argument.is_empty then
					error := locale.translation_in_context ("Empty AutoProof argument.", "command.autoproof")
				elseif argument ~ "-verify" or else argument ~ "-autoproof" then
						-- Accept the older repeated option form as well.
				elseif argument.starts_with ("-") then
					legacy_value := Void
					if not a.after and then a.item.is_integer_32 then
						legacy_value := a.item
						a.forth
					end
					parse_legacy_option (argument, legacy_value, {E2B_SHARED_CONTEXT}.options)
				elseif argument.index_of (delimiter, 1) > 0 and then not is_drive_path (argument) then
					parse (argument, {E2B_SHARED_CONTEXT}.options)
				else
					autoproof_command.add_selection (argument)
				end
				if attached error as e then
					error := locale.formatted_string (locale.translation_in_context ("Error in AutoProof argument %"$1%": $2", "command.autoproof"), argument, e)
				end
			end
			if not attached error then
				Result := autoproof_command
			end
		end

feature {NONE} -- Query

	is_drive_path (argument: READABLE_STRING_32): BOOLEAN
			-- Is `argument` a Windows drive-qualified path?
		do
			Result := argument.count >= 3 and then argument [1].is_alpha and then
				argument [2] = ':' and then (argument [3] = '/' or argument [3] = '\')
		end

feature {NONE} -- Modification

	add_feature (input: READABLE_STRING_32; delimiter_index: like {READABLE_STRING_32}.index_of)
			-- Add the feature of identified by `input` after position in the format "CLASS_NAME.feature_name" to the set of features to verify.
			-- Report an error if the input does not follow the format.
		require
			not attached error
			delimiter_index >= 0
			delimiter_index < input.count
		local
			dot_index: like {READABLE_STRING_32}.index_of
		do
			dot_index := input.index_of ('.', delimiter_index + 1)
			if dot_index = 0 then
				error := locale.translation_in_context ("Invalid feature name format (expected: CLASS_NAME.feature_name).", "command.autoproof")
			elseif dot_index = delimiter_index + 1 then
				error := locale.translation_in_context ("Empty class name.", "command.autoproof")
			elseif dot_index = input.count then
				error := locale.translation_in_context ("Empty feature name.", "command.autoproof")
			else
				autoproof_command.add_feature (input.tail (input.count - dot_index), input.substring (delimiter_index + 1, dot_index - 1))
			end
		end

	add_class (c: READABLE_STRING_32)
			-- Add the class of name `c` to the set of classes to verify.
		require
			not attached error
			not c.is_empty
		do
			autoproof_command.add_class (c)
		ensure
			not attached error
		end

	add_group (g: READABLE_STRING_32)
			-- Add the class of name `c` to the set of classes to verify.
		require
			not attached error
			not g.is_empty
		do
			autoproof_command.add_group (g)
		ensure
			not attached error
		end

feature {NONE} -- Input

	name_verify: STRING_32 = "verify"
	name_autoproof: STRING_32 = "autoproof"
	name_boogie: STRING_32 = "boogie"
			-- The AutoProof option name.

	false_string: STRING_32 = "false"
			-- The string for the boolean value "false".

	true_string: STRING_32 = "true"
			-- The string for the boolean value "true".

	boolean_values: SPECIAL [READABLE_STRING_32]
			-- The set of boolean values.
		once
			Result := (<<false_string, true_string>>).area
		end

	cluster_string: STRING_32 = "cluster"
			-- The string for the collection value "cluster".

	override_string: STRING_32 = "override"
			-- The string for the collection value "override".

	collection_values: SPECIAL [READABLE_STRING_32]
			-- The set of values of option `option_collection`.
		once
			Result := (<<cluster_string, override_string>>).area
		end

feature {NONE} -- AutoProof settings

	keys: SPECIAL [READABLE_STRING_32]
			-- <Precursor>
		once
			Result := (<<
				option_arithmetic_fresh,
				option_arithmetic_trigger,
				option_auto_inlining,
				option_auto_unrolling,
				option_bulk,
				option_class,
				option_collection,
				option_feature,
				option_forks,
				option_group,
				option_html,
				option_independent_invariant_check,
				option_inlining_depth,
				option_measure,
				option_nonvariant,
				option_overflow,
				option_ownership,
				option_postcondition_predicate,
				option_print_time,
				option_semantic_collaboration_defaults,
				option_timeout,
				option_trigger,
				option_two_step,
				option_unrolling_depth
			>>).area
		end

	option_arithmetic_fresh: STRING_32 = "arithfresh"
	option_arithmetic_trigger: STRING_32 = "arithtrigger"
	option_auto_inlining: STRING_32 = "autoinline"
	option_auto_unrolling: STRING_32 = "autounroll"
	option_bulk: STRING_32 = "bulk"
	option_class: STRING_32 = "class"
	option_collection: STRING_32 = "collection"
	option_feature: STRING_32 = "feature"
	option_forks: STRING_32 = "forks"
	option_group: STRING_32 = "group"
	option_html: STRING_32 = "html"
	option_independent_invariant_check: STRING_32 = "independent"
	option_inlining_depth: STRING_32 = "inlinedepth"
	option_measure: STRING_32 = "measure"
	option_nonvariant: STRING_32 = "nonvariant"
	option_overflow: STRING_32 = "overflow"
	option_ownership: STRING_32 = "ownership"
	option_postcondition_predicate: STRING_32 = "postpredicate"
	option_print_time: STRING_32 = "printtime"
	option_semantic_collaboration_defaults: STRING_32 = "scdefaults"
	option_timeout: STRING_32 = "timeout"
	option_trigger: STRING_32 = "trigger"
	option_two_step: STRING_32 = "twostep"
	option_unrolling_depth: STRING_32 = "unrolldepth"

feature {NONE} -- Basic operations

	parse_value (input: READABLE_STRING_32; delimiter_index: INTEGER; option: READABLE_STRING_32; options: E2B_OPTIONS)
			-- <Precursor>
		local
			b: BOOLEAN
			s: READABLE_STRING_32
		do
			if option = option_feature then
				add_feature (input, delimiter_index)
			elseif option = option_class then
				add_class (input.substring (delimiter_index + 1, input.count))
			elseif option = option_group then
				add_group (input.substring (delimiter_index + 1, input.count))
			elseif option = option_collection then
				if attached value_from_list (collection_values, input, delimiter_index, False) as v then
					if v = cluster_string then
						autoproof_command.add_cluster_collection
					elseif v = override_string then
						autoproof_command.add_override_collection
					else
						check is_collection_known: False end
					end
				else
					error := conf_interface_names.e_parse_string_invalid_value
						(option, input.substring (delimiter_index + 1, input.count), collection_values)
				end
			elseif
				option = option_forks or else
				option = option_inlining_depth or else
				option = option_timeout or else
				option = option_unrolling_depth
			then
					-- Integer setting.
				s := input.substring (delimiter_index + 1, input.count)
				if
					not s.is_integer_32 or else
					not attached s.to_integer_32 as n or else
					n <= 0
				then
					error := conf_interface_names.e_parse_string_invalid_value (option, s, <<"1 .. " + {INTEGER_32}.max_value.out>>)
				else
					apply_integer_option (option, n, options)
				end
			elseif attached value_from_list (boolean_values, input, delimiter_index, True) as v then
					-- Boolean setting.
				b := v = true_string
				apply_boolean_option (option, b, options)
			else
				error := conf_interface_names.e_parse_string_invalid_value
					(option, input.substring (delimiter_index + 1, input.count), boolean_values)
			end
		end

	parse_legacy_option (argument: READABLE_STRING_32; value: detachable READABLE_STRING_32; options: E2B_OPTIONS)
			-- Normalize legacy verifier settings and pass specialized flags to the command.
		local
			key: READABLE_STRING_32
			setting: INTEGER
		do
			key := argument.substring (2, argument.count)
			if attached value as v then
				setting := v.to_integer_32
			end
			if key.same_string (option_timeout) then
				apply_integer_option (key, if value /= Void then setting else options.timeout end, options)
			elseif key.same_string (option_inlining_depth) then
				apply_integer_option (key, if value /= Void then setting.max (0) else options.max_recursive_inlining_depth end, options)
			elseif key.same_string (option_unrolling_depth) then
				apply_integer_option (key, if value /= Void then setting.max (0) else options.loop_unrolling_depth end, options)
			elseif key.same_string ("forked") then
				apply_boolean_option (option_bulk, False, options)
				apply_integer_option (option_forks, if value /= Void then setting.max (1) else options.max_parallel_boogies end, options)
			elseif is_boolean_option (key) then
				apply_boolean_option (key, True, options)
			elseif key.count > 2 and then key.starts_with ("no") and then attached key.substring (3, key.count) as k and then is_boolean_option (k) then
				apply_boolean_option (k, False, options)
			else
				autoproof_command.add_legacy_option (argument)
				if attached value as v then
					autoproof_command.add_legacy_option (v)
				end
			end
		end

	is_boolean_option (key: READABLE_STRING_32): BOOLEAN
			-- Does `key` name a recognized boolean setting?
		do
			Result := not key.same_string (option_class) and then not key.same_string (option_collection) and then not key.same_string (option_feature) and then
				not key.same_string (option_group) and then not key.same_string (option_forks) and then not key.same_string (option_inlining_depth) and then
				not key.same_string (option_timeout) and then not key.same_string (option_unrolling_depth) and then
				(across keys as known some known.same_string (key) end)
		end

	apply_integer_option (option: READABLE_STRING_32; value: INTEGER; options: E2B_OPTIONS)
			-- Apply an integer setting in either argument syntax.
		do
			if option.same_string (option_forks) then
				options.set_max_parallel_boogies (value)
			elseif option.same_string (option_inlining_depth) then
				options.set_max_recursive_inlining_depth (value)
			elseif option.same_string (option_timeout) then
				options.set_is_enforcing_timeout (True)
				options.set_timeout (value)
			elseif option.same_string (option_unrolling_depth) then
				options.set_loop_unrolling_depth (value)
			else
				check is_setting_known: False end
			end
		end

	apply_boolean_option (option: READABLE_STRING_32; b: BOOLEAN; options: E2B_OPTIONS)
			-- Apply a boolean setting in either argument syntax.
		do
			if option.same_string (option_arithmetic_fresh) then
				options.set_arithmetic_extracted (b)
			elseif option.same_string (option_arithmetic_trigger) then
				options.set_triggering_on_arithmetic (b)
			elseif option.same_string (option_auto_inlining) then
				options.set_automatic_inlining_enabled (b)
			elseif option.same_string (option_auto_unrolling) then
				options.set_automatic_loop_unrolling_enabled (b)
			elseif option.same_string (option_bulk) then
				options.set_bulk_verification_enabled (b)
			elseif option.same_string (option_html) then
				autoproof_command.set_html (b)
			elseif option.same_string (option_independent_invariant_check) then
				options.set_inv_check_independent (b)
			elseif option.same_string (option_measure) then
				autoproof_command.set_measured (b)
			elseif option.same_string (option_nonvariant) then
				options.set_ignoring_nonvariant (not b)
			elseif option.same_string (option_overflow) then
				options.set_checking_overflow (b)
			elseif option.same_string (option_ownership) then
				options.set_ownership_enabled (b)
			elseif option.same_string (option_postcondition_predicate) then
				options.set_postcondition_predicate_enabled (b)
			elseif option.same_string (option_print_time) then
				options.set_print_time (b)
			elseif option.same_string (option_semantic_collaboration_defaults) then
				options.set_ownership_defaults_enabled (b)
			elseif option.same_string (option_trigger) then
				options.set_generating_triggers (b)
			elseif option.same_string (option_two_step) then
				options.set_two_step_verification_enabled (b)
			else
				check is_setting_known: False end
			end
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
