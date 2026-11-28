note
	description: "[
		Command to launch AutoProof.
		
		Can be added to toolbars and menus.
		Can be executed using stones.
	]"

class
	ES_AUTOPROOF_COMMAND

inherit

	EB_TOOLBARABLE_AND_MENUABLE_COMMAND
		redefine
			tooltext,
			new_sd_toolbar_item,
			new_mini_sd_toolbar_item,
			initialize_sd_toolbar_item
		end

	SHARED_EIFFEL_PROJECT

	SHARED_WORKBENCH

	SHARED_ERROR_HANDLER

	COMPILER_EXPORTER

	EB_SHARED_WINDOW_MANAGER

	E2B_SHARED_CONTEXT

create
	make

feature {NONE} -- Initialization

	make
			-- Creation method.
		do
			enable_sensitive
			create proof_history.make (16)
			create proof_inputs.make (8)
			set_up_menu_items
		end

feature -- Execution

	execute
			-- Execute menu command.
		do
			execute_proof_current_item
		end

	execute_with_stone (a_stone: STONE)
			-- Execute with `a_stone'.
		do
			execute_with_stone_content (a_stone, Void)
		end

	execute_with_stone_content (a_stone: STONE; a_content: SD_CONTENT)
			-- Execute with `a_stone'.
		local
			l_save_confirm: ES_DISCARDABLE_COMPILE_SAVE_FILES_PROMPT
			l_classes: DS_ARRAYED_LIST [CLASS_I]
		do
			if not eiffel_project.is_compiling then
				if window_manager.has_modified_windows then
					create l_classes.make_default
					window_manager.all_modified_classes.do_all (agent l_classes.force_last)
					create l_save_confirm.make (l_classes)
					l_save_confirm.set_button_action (l_save_confirm.dialog_buttons.yes_button, agent save_compile_and_verify (a_stone))
					l_save_confirm.set_button_action (l_save_confirm.dialog_buttons.no_button, agent compile_and_verify (a_stone))
					l_save_confirm.show_on_active_window
				else
					compile_and_verify (a_stone)
				end
			end
		end

	stop_verification
			-- Stop running verification.
		local
			l_autoproof: E2B_AUTOPROOF
			l_error: E2B_AUTOPROOF_ERROR
		do
			l_autoproof := (create {ES_AUTOPROOF_BENCH_HELPER}).autoproof
			if l_autoproof.is_running then
				l_autoproof.cancel
				enable_tool_button
				window_manager.display_message ("AutoProof canceled")

				event_list.prune_event_items (diagnostic_cookie)

				create l_error
				l_error.set_type ("canceled")
				l_error.set_message ("Execution canceled by user.")
				event_list.put_event_item (diagnostic_cookie, create {E2B_VERIFICATION_EVENT}.make (l_error))
			end
		end

	feature_proof_status (a_feature: E_FEATURE): READABLE_STRING_32
			-- Latest usable proof status of the ordinary routine in this class.
		local
			l_type: E2B_CL_TYPE_A
		do
			check_proof_freshness
			Result := "Unverified"
			l_type := (create {E2B_CLASS_C}.make (a_feature.associated_class)).actual_type
			across proof_history as entry loop
				if attached entry.data as r and then attached r.proof_type as t and then
					t.same_as (l_type) and then not r.is_creation_proof and then
					attached r.context_feature as f and then f.feature_id = a_feature.feature_id
				then
					if attached {E2B_SUCCESSFUL_VERIFICATION} r then
						Result := "Proven"
					elseif attached {E2B_INCONCLUSIVE_RESULT} r then
						Result := "Inconclusive"
					else
						Result := "Proof failed"
					end
				end
			end
		end

feature {NONE} -- Basic operations

	save_compile_and_verify (a_stone: STONE)
			-- Save modified windows, compile project and start verification.
		do
			window_manager.save_all_before_compiling
			compile_and_verify (a_stone)
		end

	compile_and_verify (a_stone: STONE)
			-- Compile project and start verification.
		local
			l_helper: ES_AUTOPROOF_BENCH_HELPER
			l_dialog: ES_INFORMATION_PROMPT
		do
			if workbench.is_changed then
				eiffel_project.quick_melt (True, True, True)
			end
			if eiffel_project.successful then
				create l_helper
				if l_helper.autoproof.is_running then
					create l_dialog.make_standard ("AutoProof is already running.%NPlease wait until previous verification is finished.")
					l_dialog.show_on_active_window
				else
					verify (a_stone)
				end
			end
		end

	verify (a_stone: STONE)
			-- Verify `a_stone'.
		local
			l_context: E2B_SHARED_CONTEXT
			l_generation: NATURAL_64
		do
			register_invalidation
			check_proof_freshness
			forget_requested_proofs (a_stone)
			event_list.prune_event_items (diagnostic_cookie)
			l_generation := proof_generation
			last_proof_configuration := proof_configuration
			autoproof := (create {ES_AUTOPROOF_BENCH_HELPER}).autoproof
			autoproof.reset

			if attached {FEATURE_STONE} a_stone as s then
				load_feature (s.e_feature)
			elseif attached {CLASSI_STONE} a_stone as s then
				load_class (s.class_i)
			elseif attached {CLUSTER_STONE} a_stone as s then
				if s.is_cluster then
					load_cluster (s.cluster_i)
				else
					load_group (s.group)
				end
			elseif attached {DATA_STONE} a_stone as s then
				if attached {LIST [CONF_GROUP]} s.data as g then
					from
						g.start
					until
						g.after
					loop
						if attached {CLUSTER_I} g.item_for_iteration as c then
							load_cluster (c)
						end
						g.forth
					end
				end
			else
				across eiffel_universe.groups as g loop
						-- Only load top-level clusters, as they are loaded recursively afterwards.
					if
						attached {CLUSTER_I} g as c and then
						c.parent_cluster = Void
					then
						load_cluster (c)
					end
				end
			end
			disable_tool_button
			create l_context
			l_context.status_notifier_agent_cell.put (agent window_manager.display_message)
			window_manager.display_message ("AutoProof running")

			if options.is_bulk_verification_enabled then
				autoproof.add_notification (agent process_result (?, l_generation))
				autoproof.verify
			else
				autoproof.add_notification (agent process_partial_result (?, l_generation))
				autoproof.verify_forked
			end
		end

	process_result (a_result: E2B_RESULT; a_generation: NATURAL_64)
			-- Process verification result.
		do
			publish_results (a_result, a_generation)
			show_proof_tool
			enable_tool_button
			if options.is_full_coverage_test_generation_enabled then
				window_manager.display_message ("Test generation started")
				start_timer
				proof2test.generate_tests (options.init_states_of_counterexamples)
				options.init_states_of_counterexamples.wipe_out
				stop_timer
				eiffel_project.discover_melt
			    window_manager.display_message ("Test generation finished. The generated test cases are in the file" + proof2test.test_file_name)
			else
				window_manager.display_message ("AutoProof finished")
			end
				-- Enable Proof2Test
			-- if a_result.has_verification_errors then
				-- if attached proof_tool as t and then t.is_tool_instantiated then
				--	t.panel.proof2test_button.enable_sensitive
				--end
			-- else
			--	if attached proof_tool as t and then t.is_tool_instantiated then
			--		t.panel.proof2test_button.disable_sensitive
			--	end
			--end

		end

	process_partial_result (a_result: E2B_RESULT; a_generation: NATURAL_64)
			-- Process verification result.
		do
			publish_results (a_result, a_generation)
			if autoproof.is_finished then
				show_proof_tool
				enable_tool_button
			end
		end

	proof_history: STRING_TABLE [E2B_VERIFICATION_EVENT]
			-- Current proof overview, keyed by Boogie procedure.

	proof_inputs: HASH_TABLE [STRING, PATH]
			-- Theory snapshot for the current overview.

	last_proof_configuration: detachable STRING
			-- Verification settings under which the current generation was started.

	proof_configuration: STRING
			-- Settings that change the proof obligations.
		do
			Result := options.is_ownership_enabled.out + options.is_ownership_defaults_enabled.out +
				options.is_checking_overflow.out + options.is_sound_loop_unrolling_enabled.out +
				options.is_ignoring_nonvariant.out + options.is_inv_check_independent.out +
				options.is_postcondition_predicate_enabled.out + options.is_automatic_loop_unrolling_enabled.out +
				options.loop_unrolling_depth.out + options.is_full_coverage_test_generation_enabled.out +
				options.is_full_mcdc_test_generation_enabled.out + options.is_postcondition_mutation_enabled.out
		end

	proof_generation: NATURAL_64
			-- Incremented each time the proof inputs are invalidated.

	freshness_timer: detachable EV_TIMEOUT
			-- Detect source edits even when the overview is already open.

	diagnostic_cookie: UUID
		once
			Result := {UUID_GENERATOR}.generate_uuid
		end

	register_invalidation
		do
			if not attached freshness_timer then
				eiffel_project.manager.compile_start_agents.extend (agent on_project_change)
				eiffel_project.manager.close_agents.extend (agent on_project_change)
				create freshness_timer.make_with_interval (500)
				freshness_timer.actions.extend (agent check_proof_freshness)
			end
		end

	on_project_change
			-- A compiler or close action can replace the classes being verified.
		do
			invalidate_proofs
			if attached autoproof as l_prover and then l_prover.is_running then
				l_prover.cancel
				enable_tool_button
			end
		end

	check_proof_freshness
		do
			if (not proof_history.is_empty or else (attached autoproof as a and then a.is_running)) and then
				(window_manager.has_modified_windows or else workbench.is_changed or else eiffel_project.is_compiling or else
					last_proof_configuration /~ proof_configuration or else
					(across proof_inputs as input some not file_content_matches (@ input.key, input) end))
			then
				invalidate_proofs
			end
		end

	invalidate_proofs
			-- Conservatively revoke all proofs when the compiled project can change.
		do
			proof_generation := proof_generation + 1
			proof_history.wipe_out
			proof_inputs.wipe_out
			if attached service_consumer.service as l_service and then l_service.is_interface_usable then
				l_service.prune_event_items (event_context_cookie)
				l_service.prune_event_items (diagnostic_cookie)
			end
		end

	file_content_matches (a_path: PATH; a_content: STRING): BOOLEAN
			-- Does the file still contain the bytes used by the solver?
		local
			l_file: PLAIN_TEXT_FILE
			l_failed: BOOLEAN
			l_count: INTEGER
		do
			if l_failed then
				Result := False
			else
				create l_file.make_with_path (a_path)
				if l_file.exists and then l_file.is_readable then
					l_file.open_read
					l_count := l_file.count
					if l_count = 0 then
						Result := a_content.is_empty
					else
						l_file.read_stream (l_count)
						Result := l_file.last_string.same_string (a_content)
					end
					l_file.close
				end
			end
		rescue
			if attached l_file and then l_file.is_open_read then
				l_file.close
			end
			l_failed := True
			retry
		end

	forget_requested_proofs (a_stone: detachable STONE)
			-- Remove old outcomes for the scope being retried.
		local
			l_remove: ARRAYED_LIST [READABLE_STRING_GENERAL]
		do
			create l_remove.make (0)
			across proof_history as entry loop
				if attached entry.data.proof_type as t then
					if attached {FEATURE_STONE} a_stone as f then
						if t.base_class.class_id = f.e_feature.associated_class.class_id and then
							attached entry.data.context_feature as r and then r.feature_id = f.e_feature.feature_id
						then
							l_remove.extend (@ entry.key)
						end
					elseif attached {CLASSI_STONE} a_stone as c and then attached c.class_i.compiled_class as l_class then
						if t.base_class.class_id = l_class.class_id then
							l_remove.extend (@ entry.key)
						end
					else
						l_remove.extend (@ entry.key)
					end
				end
			end
			across l_remove as key loop
				event_list.prune_event_item (proof_history [key])
				proof_history.remove (key)
			end
		end

	publish_results (a_result: E2B_RESULT; a_generation: NATURAL_64)
			-- Record genuine verification outcomes for the current generation.
		local
			l_event: E2B_VERIFICATION_EVENT
			l_is_proof: BOOLEAN
		do
			check_proof_freshness
			if a_generation = proof_generation and then
				(not a_result.have_consistent_proof_inputs or else
					(across a_result.proof_inputs as input some not file_content_matches (@ input.key, input) end))
			then
				invalidate_proofs
			end
			if a_generation = proof_generation and then not window_manager.has_modified_windows then
				l_is_proof := not (options.is_full_coverage_test_generation_enabled or
					options.is_full_mcdc_test_generation_enabled or options.is_postcondition_mutation_enabled or
					options.is_generate_fix_enabled or
					options.is_generate_minimal_counterexample_enabled or options.is_generate_new_counterexample_enabled) and then
					options.is_sound_loop_unrolling_enabled and then not a_result.proof_inputs.is_empty and then
					not (across a_result.autoproof_errors as error some error.type.same_string ("Boogie") end)
				if l_is_proof then
					across a_result.proof_inputs as input loop
						proof_inputs.force (input, @ input.key)
					end
				end
				across a_result.verification_results as r loop
					create l_event.make (r)
					if l_is_proof and then attached r.proof_name as key then
						if attached proof_history.item (key) as l_previous then
							event_list.prune_event_item (l_previous)
						end
						proof_history.force (l_event, key)
						event_list.put_event_item (event_context_cookie, l_event)
					elseif not attached {E2B_SUCCESSFUL_VERIFICATION} r then
							-- Never present synthesized test outcomes as proofs.
						event_list.put_event_item (diagnostic_cookie, l_event)
					end
				end
			end
		end

	event_context_cookie: UUID
			-- Context cookie for AutoProof events.
		once
			Result := {UUID_GENERATOR}.generate_uuid
		end

	proof_tool: detachable ES_AUTOPROOF_TOOL
			-- Proof tool (if applicable).
		local
			l_window: EB_DEVELOPMENT_WINDOW
		do
			l_window := window_manager.last_focused_development_window
			if not l_window.is_recycled and then l_window.is_visible and then l_window = window_manager.last_focused_development_window then
				Result := {ES_AUTOPROOF_TOOL} / l_window.shell_tools.tool ({ES_AUTOPROOF_TOOL})
			end
		end

	show_proof_tool
			-- Shows the proof tool
		do
			if attached proof_tool as t and then not t.is_recycled then
				t.show (True)
			end
		end

	disable_tool_button
			-- Disable proof button on tool.
		do
			if attached proof_tool as t and then t.is_tool_instantiated then
				t.panel.proof_button.disable_sensitive
				t.panel.stop_button.enable_sensitive
			end
		end

	enable_tool_button
			-- Enable proof button on tool.
		do
			if attached proof_tool as t and then t.is_tool_instantiated then
				t.panel.proof_button.enable_sensitive
				t.panel.stop_button.disable_sensitive
			end
		end

feature {NONE}

	load_feature (a_feature: E_FEATURE)
			-- Load `a_feature' for verification.
		do
			autoproof.add_feature_of_class (create {E2B_FEATURE_I}.make (a_feature.associated_feature_i),
				create {E2B_CLASS_C}.make (a_feature.associated_class))
		end

	load_class (a_class: CLASS_I)
			-- Load `a_class' for verification.
		do
			if a_class.is_compiled then
				check a_class.compiled_class /= Void end
				autoproof.add_class (create {E2B_CLASS_C}.make (a_class.compiled_class))
			end
		end

	load_cluster (g: CLUSTER_I)
			-- Load `g` for verification.
		require
			attached g
		do
			autoproof.add_group (g)
		end

	load_group (g: CONF_GROUP)
			-- Load `g` for verification.
		require
			attached g
		do
			autoproof.add_group (g)
		end

feature -- Items

	new_sd_toolbar_item (display_text: BOOLEAN): EB_SD_COMMAND_TOOL_BAR_DUAL_POPUP_BUTTON
			-- <Precursor>
		do
			create Result.make (Current)
			initialize_sd_toolbar_item (Result, display_text)
			Result.select_actions.extend (agent execute_last_action)

			Result.drop_actions.extend (agent execute_with_stone)
			Result.drop_actions.set_veto_pebble_function (agent droppable)
		end

	new_mini_sd_toolbar_item: EB_SD_COMMAND_TOOL_BAR_BUTTON
			-- <Precursor>
		do
			Result := Precursor {EB_TOOLBARABLE_AND_MENUABLE_COMMAND}
			Result.drop_actions.extend (agent execute_with_stone)
			Result.drop_actions.set_veto_pebble_function (agent droppable)
		end

	initialize_sd_toolbar_item (a_item: EB_SD_COMMAND_TOOL_BAR_DUAL_POPUP_BUTTON; display_text: BOOLEAN)
			-- <Precursor>
		do
			Precursor (a_item, display_text)
			a_item.set_menu_function (agent drop_down_menu)
		end

feature -- Status report

	droppable (a_pebble: ANY): BOOLEAN
			-- Can user drop `a_pebble' on `Current'?
		do
			Result :=
				(attached {FEATURE_STONE} a_pebble) or else
				(attached {CLASSI_STONE} a_pebble as s and then s.class_i.is_compiled) or else
				(attached {CLUSTER_STONE} a_pebble) or else
				(attached {DATA_STONE} a_pebble as s and then attached {LIST [CONF_GROUP]} s.data)
		end

feature {NONE} -- Implementation

	autoproof: E2B_AUTOPROOF
			-- AutoProof instance.

	proof2test: E2B_PROOF_TO_TEST
			-- Proof2Test instance
		once
			create Result.make
		end

	pixmap: EV_PIXMAP
			-- Pixmap representing the command.
		do
			Result := pixmaps.icon_pixmaps.verifier_verify_icon
		end

	pixel_buffer: EV_PIXEL_BUFFER
			-- Pixel buffer representing the command.
		do
			Result := pixmaps.icon_pixmaps.verifier_verify_icon_buffer
		end

	execute_proof_current_item
			-- Proof current item
		local
			l_window: EB_DEVELOPMENT_WINDOW
		do
			last_execution := agent execute_proof_current_item
			proof_current_item_item.enable_select
			proof_parent_item_item.disable_select
			proof_system_item.disable_select

			l_window := window_manager.last_focused_development_window
			if droppable (l_window.stone) then
				execute_with_stone (l_window.stone)
			end
		end

	execute_proof_parent_cluster
			-- Proof parent cluster of window item.
		local
			l_window: EB_DEVELOPMENT_WINDOW
			l_cluster_stone: CLUSTER_STONE
		do
			last_execution := agent execute_proof_parent_cluster
			proof_current_item_item.disable_select
			proof_parent_item_item.enable_select
			proof_system_item.disable_select

			l_window := window_manager.last_focused_development_window
			if attached {CLASSC_STONE} l_window.stone as l_stone then
				create l_cluster_stone.make (l_stone.group)
				execute_with_stone (l_cluster_stone)
			elseif attached {CLUSTER_STONE} l_window.stone as l_stone then
				if l_stone.cluster_i.parent_cluster /= Void then
					create l_cluster_stone.make (l_stone.cluster_i.parent_cluster)
				end
				execute_with_stone (l_cluster_stone)
			end
		end

	execute_proof_system
			-- Proof whole system (excluding libraries).
		do
			last_execution := agent execute_proof_system
			proof_current_item_item.disable_select
			proof_parent_item_item.disable_select
			proof_system_item.enable_select

			execute_with_stone (Void)
		end

	execute_last_action
			-- Execute same action as last time.
		do
			last_execution.call ([])
		end

feature {NONE} -- Implementation

	frozen service_consumer: SERVICE_CONSUMER [EVENT_LIST_S]
			-- Access to an event list service {EVENT_LIST_S} consumer.
		once
			create Result
		ensure
			result_attached: Result /= Void
		end

	frozen event_list: EVENT_LIST_S
			-- Access to an event list service.
		do
			check service_consumer.service /= Void end
			Result := service_consumer.service
		end

	set_up_menu_items
			-- Set up menu items of proof button
		do
			last_execution := agent execute_proof_current_item
			create proof_current_item_item.make_with_text_and_action ("Verify current item", agent execute_proof_current_item)
			proof_current_item_item.toggle
			create proof_parent_item_item.make_with_text_and_action ("Verify parent cluster of current item", agent execute_proof_parent_cluster)
			create proof_system_item.make_with_text_and_action ("Verify system", agent execute_proof_system)
		end

	drop_down_menu: EV_MENU
			-- Drop down menu for `new_sd_toolbar_item'.
		once
			create Result
			Result.extend (proof_current_item_item)
			Result.extend (proof_parent_item_item)
			Result.extend (proof_system_item)
		ensure
			not_void: Result /= Void
		end

	last_execution: PROCEDURE
			-- Last executed actions

	proof_current_item_item: EV_CHECK_MENU_ITEM
			-- Menu item to proof current item

	proof_parent_item_item: EV_CHECK_MENU_ITEM
			-- Menu item to proof parent item

	proof_system_item: EV_CHECK_MENU_ITEM
			-- Menu item to proof system

	menu_name: STRING_GENERAL
			-- Name as it appears in the menu (with & symbol).
		do
			Result := "Verify"
		end

	tooltip: STRING_GENERAL
			-- Tooltip for the toolbar button.
		do
			Result := "Verify class or cluster"
		end

	tooltext: STRING_GENERAL
			-- Text for the toolbar button.
		do
			Result := "Verify"
		end

	description: STRING_GENERAL
			-- Description for this command.
		do
			Result := "Verify class or cluster"
		end

	name: STRING_GENERAL
			-- Name of the command. Used to store the command in the
			-- preferences.
		do
			Result := "AutoProof"
		end

note
	date: "$Date$"
	revision: "$Revision$"
	copyright:
		"Copyright (c) 2012-2014 ETH Zurich",
		"Copyright (c) 2018 Politecnico di Milano",
		"Copyright (c) 2021-2022 Schaffhausen Institute of Technology"
	author: "Julian Tschannen", "Alexander Kogtenkov"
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
