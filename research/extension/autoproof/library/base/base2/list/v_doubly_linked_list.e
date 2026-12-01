note
	description: "[
			Doubly linked lists.
			Random access takes linear time.
			Once a position is found, inserting or removing elements to the left and right of it takes constant time
			and doesn't require reallocation of other elements.
		]"
	author: "Nadia Polikarpova"
	revised_by: "Alexander Kogtenkov"
	model: sequence, has_link_cells, releases_link_cells
	manual_inv: true
	false_guards: true

class
	V_DOUBLY_LINKED_LIST [G]

inherit
	V_LIST [G]
		rename
			cell_sequence as cells
		redefine
			append,
			cells,
			default_create,
			first,
			last,
			is_equal_,
			remove,
			reverse
		end

feature -- Initialization

	default_create
			-- Create an empty list.
		note
			status: creator
		do
			has_link_cells := True
			releases_link_cells := True
			create cells
			create sequence
		ensure then
			empty_sequence: sequence.is_empty
			empty_cells: cells.is_empty
			no_observers: observers.is_empty
		end

	copy_ (other: V_LIST [G])
			-- Initialize by copying all the items of `other'.
		note
			explicit: wrapping
		require
			observers_open: ∀ o: observers ¦ o.is_open
		local
			i: V_LIST_ITERATOR [G]
		do
			if other /= Current then
				wipe_out
				check other.inv_only ("cursor_capacity") end
				i := other.new_cursor
				check i.inv_only ("sequence_definition") end
				append (i)
				other.forget_iterator (i)
			end
		ensure
			observers_open: ∀ o: observers ¦ o.is_open
			sequence_effect: sequence ~ other.sequence
			other_sequence_effect: other.sequence ~ old other.sequence
			self_copy_preserves_cells: other = Current implies cells ~ old cells
			copied_cells_fresh: other /= Current implies (∀ j: 1 |..| cells.count ¦ attached cells [j] as c and then c.is_fresh)
			observers_preserved: other.observers ~ old other.observers
			modify_model ("sequence", Current)
			modify_field (["observers", "closed"], other)
		end

feature -- Access

	item alias "[]" (i: INTEGER): G assign put
			-- Value at position `i'.
		do
			check inv end
			Result := cell_at (i).item
		end

	first: G
			-- First element.
		do
			check inv end
			if attached first_cell as c then
				Result := c.item
			else
				check from_precondition: False then end
			end
		end

	last: G
			-- Last element.
		do
			check inv end
			if attached last_cell as c then
				Result := c.item
			else
				check from_precondition: False then end
			end
		end

feature -- Iteration

	at (i: INTEGER): V_DOUBLY_LINKED_LIST_ITERATOR [G]
			-- New iterator pointing at position `i'.
		note
			status: impure
		do
			create Result.make (Current)
			check Result.inv end
			check inv_only ("lower_definition") end
			if i < 1 then
				Result.go_before
			elseif i > count then
				Result.go_after
			else
				Result.go_to (i)
			end
		end

feature -- Comparison

	is_equal_ (other: like Current): BOOLEAN
			-- Is list made of the same values in the same order as `other'?
			-- (Use reference comparison.)
		local
			c1, c2: V_DOUBLY_LINKABLE [G]
			i_: INTEGER
		do
			if other = Current then
				Result := True
			elseif count = other.count then
				Result := True
				c1 := first_cell
				c2 := other.first_cell
				check
					inv
					other.inv
				end
				if attached c1 then
					if not attached c2 then
						check from_same_count_and_non_empty: False then end
					end
					from
						i_ := 1
					invariant
						1 <= i_ and i_ <= sequence.count + 1
						inv
						other.inv
						i_ <= sequence.count implies c1 = cells [i_] and c2 = other.cells [i_]
						i_ = sequence.count + 1 implies c1 = Void and c2 = Void
						if Result
							then ∀ k: 1 |..| (i_ - 1) ¦ sequence [k] = other.sequence [k]
							else sequence [i_ - 1] /= other.sequence [i_ - 1] end
					until
						c1 = Void or not Result
					loop
						if not attached c2 then
							check from_exit_condition_and_loop_invariant: False then end
						end
						Result := c1.item = c2.item
						c1 := c1.right
						c2 := c2.right
						i_ := i_ + 1
					variant
						sequence.count - i_
					end
				else
					check from_condition: not attached c2 then end
				end
			end
		end

feature -- Replacement

	put (v: G; i: INTEGER)
			-- Associate `v' with index `i'.
		note
			explicit: wrapping
		do
			check inv end
			put_cell (v, cell_at (i), i)
		ensure then
			cells_preserved: cells ~ old cells
		end

	reverse
			-- Reverse the order of elements.
		note
			explicit: wrapping
		local
			rest, next: V_DOUBLY_LINKABLE [G]
			rest_cells, remaining_cells: MML_SEQUENCE [V_DOUBLY_LINKABLE [G]]
		do
			lemma_cells_distinct
			unwrap
			from
				last_cell := first_cell
				rest := first_cell
				if rest /= Void then
					rest.unwrap
				end
				rest_cells := cells
				first_cell := Void
				create cells
				create sequence
			invariant
				inv_only ("cells_exist")
				rest_cells.non_void
				∀ i: 2 |..| cells.count ¦ cells [i].is_wrapped
				∀ i: 2 |..| rest_cells.count ¦ rest_cells [i].is_wrapped
				attached first_cell as f implies (f.is_open and f.inv_without ("left_consistent"))
				rest = Void or else (rest.is_open and rest.inv_without ("left_consistent"))

				rest_cells.count = count_ - cells.count
				inv_only ("cells_domain", "first_cell_empty", "sequence_implementation", "cells_linked", "cells_last")
				cells.count > 0 implies first_cell = cells.first

				rest_cells.no_duplicates
				is_linked (rest_cells)
				not rest_cells.is_empty implies rest = rest_cells.first and rest_cells.last.right = Void
				rest_cells.is_empty = (rest = Void)

				attached first_cell as f implies f.left = rest
				rest /= Void implies rest.left = first_cell

				cells.old_.tail (cells.count + 1) = rest_cells
				∀ i: 1 |..| cells.count ¦ cells [i] = cells.old_ [cells.count - i + 1]
				cells.range = cells.old_.front (cells.count).range

				modify_field (["first_cell", "cells", "sequence"], Current)
				modify_model (["left", "right", "subjects", "observers"], cells.old_.range)
			until
				rest = Void
			loop
				check cells.count > 1 implies attached first_cell as f and then cells [2] = f.right end
				check rest_cells.count > 1 implies rest_cells [2] = rest.right end

				check next_old_cell: rest = cells.old_ [cells.count + 1] end
				remaining_cells := rest_cells.removed_at (1)
				check
					remaining_cells_exist: remaining_cells.non_void
					remaining_cells_exclude_head: not remaining_cells.has (rest)
					remaining_cells_linked: is_linked (remaining_cells)
					remaining_end_unchanged: not remaining_cells.is_empty implies remaining_cells.last.right = Void
				end
				check split_here: True end
				next := rest.right
				check next_in_remainder: rest_cells.count > 1 implies next = rest_cells [2] end
				reverse_step (first_cell, rest, next)
				check split_here: True end
				first_cell := rest
				check cells.prepended (rest).range = cells.range & rest end
				cells := cells.prepended (rest)
				check split_here: ∀ i: 1 |..| cells.count ¦ cells [i] = cells.old_ [cells.count - i + 1] end
				check old_prefix_step: cells.old_.front (cells.count) ~ (cells.old_.front (cells.count - 1) & rest) end
				sequence := sequence.prepended (rest.item)
				rest := next
				rest_cells := remaining_cells
				check split_here: cells.count = sequence.count end
				check split_here: inv_only ("sequence_implementation") end
				check split_here: is_linked (cells) end
				check split_here: is_linked (rest_cells) end
				check split_here: ∀ i: 2 |..| cells.count ¦ cells [i].is_wrapped end
				check split_here: ∀ i: 2 |..| rest_cells.count ¦ rest_cells [i].is_wrapped end
				check split_here: True end
			variant
				rest_cells.count
			end
			check split_here: True end
			if attached first_cell as f then
				f.wrap
			end
			wrap
		ensure then
			cell_count_preserved: cells.count = old cells.count
			cells_reversed: ∀ i: 1 |..| cells.count ¦ cells [i] = (old cells) [cells.count - i + 1]
		end

feature -- Extension

	extend_front (v: G)
			-- Insert `v' at the front.
		note
			split_invariants: "not_observer", "cells_domain", "sequence_implementation", "cells_first", "cells_last", "A2"
		local
			cell: V_DOUBLY_LINKABLE [G]
		do
			create cell.put (v)
			if attached first_cell as f then
				cell.connect_right (f)
			else
				last_cell := cell
			end
			check split_here: cell.right = first_cell end
			first_cell := cell
			count_ := count_ + 1

			cells := cells.prepended (cell)
			sequence := sequence.prepended (v)
			check split_here: cells.but_first ~ cells.old_ end
			check split_here: inv_only ("cells_exist", "cells_first", "cells_last", "cells_linked") end
			check split_here: inv_only ("cells_domain", "sequence_implementation") end
		ensure then
			cells_preserved: old cells ~ cells.but_first
			new_cell_fresh: cells.first.is_fresh
		end

	extend_back (v: G)
			-- Insert `v' at the back.
		note
			split_invariants: "not_observer", "cells_domain", "sequence_implementation", "cells_linked", "cells_first", "cells_last", "A2"
		local
			cell: V_DOUBLY_LINKABLE [G]
		do
			create cell.put (v)
			if first_cell = Void then
				first_cell := cell
			else
				if attached last_cell as l then
					l.connect_right (cell)
				else
					check from_condition: False then end
				end
			end
			check split_here: cell.right = Void end
			last_cell := cell
			count_ := count_ + 1

			cells := cells & cell
			sequence := sequence & v
			check split_here: cells.but_last ~ cells.old_ end
		ensure then
			cells_preserved: old cells ~ cells.but_last
			new_cell_fresh: cells.last.is_fresh
		end

	extend_at (v: G; i: INTEGER)
			-- Insert `v' at position `i'.
		note
			explicit: wrapping
		local
			cell: V_DOUBLY_LINKABLE [G]
		do
			check inv end
			if i = 1 then
				extend_front (v)
			elseif i = count + 1 then
				extend_back (v)
			else
				create cell.put (v)
				extend_after (cell, cell_at (i - 1), i - 1)
			end
		ensure then
			cells_preserved: cells.removed_at (i) ~ old cells
			new_cell_fresh: cells [i].is_fresh
		end

	append (input: V_ITERATOR [G])
			-- Append sequence of values produced by `input'.
		note
			status: nonvariant
		local
			previous_cells, appended_cells: like cells
		do
			from
			invariant
				is_wrapped and input.is_wrapped
				input.inv
				input.sequence.tail (input.index_).count <= {INTEGER}.max_value - 1 - sequence.count
				input.index_.old_ <= input.index_
				input.index_ <= input.sequence.count + 1
				sequence ~ sequence.old_ + input.sequence.interval (input.index_.old_, input.index_ - 1)
				cells.old_.count <= cells.count
				cells.front (cells.old_.count) ~ cells.old_
				fresh_suffix: ∀ j: 1 |..| cells.count ¦ cells.old_.count < j implies (attached cells [j] as c and then c.is_fresh)
			until
				input.after
			loop
				previous_cells := cells
				extend_back (input.item)
				check split_here: cells.count = previous_cells.count + 1 end
				check split_here: ∀ j: 1 |..| previous_cells.count ¦ cells [j] = previous_cells [j] end
				check split_here: cells [cells.count] = cells.last end
				check split_here: cells.last.is_fresh end
				check appended_prefix: cells.but_last ~ cells.front (cells.count - 1) end
				check retained_prefix: cells.front (cells.count - 1).front (cells.old_.count) ~ cells.front (cells.old_.count) end
				check split_here: ∀ j: 1 |..| previous_cells.count ¦ cells.old_.count < j implies
					(attached cells [j] as c and then c.is_fresh) end
				check split_here: ∀ j: 1 |..| cells.count ¦ cells.old_.count < j implies
					(attached cells [j] as c and then c.is_fresh) end
				appended_cells := cells
				input.forth
				check split_here: cells ~ appended_cells end
			variant
				input.sequence.count - input.index_
			end
		ensure then
			cells_preserved: cells.front (old cells.count) ~ old cells
			appended_cells_fresh: ∀ j: 1 |..| cells.count ¦ old cells.count < j implies (attached cells [j] as c and then c.is_fresh)
		end

	prepend (input: V_ITERATOR [G])
			-- Prepend sequence of values, over which `input' iterates.
		note
			explicit: wrapping
		local
			it: V_DOUBLY_LINKED_LIST_ITERATOR [G]
		do
			if not input.after then
				check input.inv end
				extend_front (input.item)
				input.forth

				it := new_cursor
				check it.inv_only ("subjects_definition", "sequence_definition") end
				check split_here: it.index_ = 1 end
				check split_here: cells.front (1).first = cells.first end
				it.insert_right (input)
				check split_here: cells.front (1).first = cells.first end
				check split_here: attached cells.first as c and then c.is_fresh end
				forget_iterator (it)
			end
		ensure then
			cells_preserved: old cells ~ cells.tail (input.sequence.count - old input.index_ + 2)
			prepended_cells_fresh: ∀ j: 1 |..| (input.sequence.count - old input.index_ + 1) ¦
				(attached cells [j] as c and then c.is_fresh)
		end

	insert_at (input: V_ITERATOR [G]; i: INTEGER)
			-- Insert sequence of values, over which `input' iterates, starting at position `i'.
		note
			explicit: wrapping
		local
			it: V_DOUBLY_LINKED_LIST_ITERATOR [G]
		do
			check inv_only ("lower_definition", "cells_domain") end
			check input.inv_only ("index_constraint") end
			check input.index_ >= 1 end
			if i = 1 then
				prepend (input)
			else
				it := at (i - 1)
				check it.inv_only ("subjects_definition", "sequence_definition") end
				it.insert_right (input)
				forget_iterator (it)
			end
		ensure then
			prefix_cells_preserved: cells.front (i - 1) ~ (old cells).front (i - 1)
			suffix_cells_preserved: cells.tail (i + (input.sequence.count - old input.index_ + 1)) ~ (old cells).tail (i)
			inserted_cells_fresh: ∀ j: i |..| (i + (input.sequence.count - old input.index_)) ¦
				(attached cells [j] as c and then c.is_fresh)
		end

feature -- Removal

	remove_front
			-- Remove first element.
		note
			explicit: wrapping
			split_invariants: "not_observer", "cells_domain", "sequence_implementation", "cells_linked", "cells_first", "cells_last", "A2"
		local
			detached_head: like first_cell
		do
			lemma_cells_distinct
			unwrap
			if attached first_cell as f then
				check split_here: f = cells.first and f.left = Void end
				first_cell := f.right
				if count_ = 1 then
					last_cell := Void
				else
					check f.right = cells [2] end
					if attached f.right as second then
						f.unwrap
						second.unwrap
						second.put_left (Void)
						f.put_right (Void)
						second.wrap
						detached_head := f
					else
						check from_condition: False then end
					end
				end
				check split_here: f.left = Void and f.right = Void end
			end
			count_ := count_ - 1

			cells := cells.removed_at (1)
			sequence := sequence.removed_at (1)
			check split_here: subjects.is_empty end
			wrap
			if attached detached_head as old_head then
				old_head.wrap
			end
		ensure then
			cells_preserved: cells ~ old cells.but_first
			removed_cell_detached: attached (old cells).first as removed and then
				removed.left = Void and then removed.right = Void and then removed.is_wrapped
			removed_item_preserved: attached (old cells).first as former_cell implies
				former_cell.item = old (cells.first.item)
		end

	remove_back
			-- Remove last element.
		note
			explicit: wrapping
			split_invariants: "not_observer", "cells_domain", "sequence_implementation", "cells_linked", "cells_first", "cells_last", "A2"
		do
			lemma_cells_distinct
			unwrap
			if attached last_cell as l then
				if count_ = 1 then
					first_cell := Void
					last_cell := Void
				else
					check cells [cells.count - 1].inv end
					check split_here: l.left = cells [cells.count - 1] end
					if attached l.left as second_last then
						check split_here: second_last.right = l end
						second_last.remove_right
						last_cell := second_last
					else
						check from_condition: False then end
					end
				end
			else
				check from_precondition: False then end
			end
			check split_here: True end
			count_ := count_ - 1

			cells := cells.removed_at (cells.count)
			sequence := sequence.removed_at (sequence.count)
			check split_here: cells ~ cells.old_.but_last end
			wrap
			check split_here: True end
		ensure then
			cells_preserved: cells ~ old cells.but_last
			removed_cell_detached: attached (old cells).last as removed and then
				removed.left = Void and then removed.right = Void and then removed.is_wrapped
			removed_item_preserved: attached (old cells).last as former_cell implies
				former_cell.item = old (cells.last.item)
		end

	remove_at (i: INTEGER)
			-- Remove element at position `i'.
		note
			explicit: wrapping
		do
			check inv end
			if i = 1 then
				remove_front
			else
				remove_after (cell_at (i - 1), i - 1)
			end
		ensure then
			cells_preserved: cells ~ old cells.removed_at (i)
			removed_cell_detached: attached (old cells) [i] as removed and then
				removed.left = Void and then removed.right = Void and then removed.is_wrapped
			removed_item_preserved: attached (old cells) [i] as former_cell implies
				former_cell.item = old (cells [i].item)
		end

	remove (v: G)
			-- Remove the first occurrence of 'v'.
		note
			status: nonvariant
		local
			it: like new_cursor
		do
			it := new_cursor
			it.search_forth (v)
			check inv_only ("cells_domain", "cells_exist", "sequence_implementation") end
			it.remove
			check it.inv_only ("target_bag_constraint", "sequence_definition") end
			forget_iterator (it)
		ensure then
			cells_effect: ∃ j: 1 |..| sequence.count.old_ ¦
				sequence.old_ [j] = v and
				not sequence.old_.front (j - 1).has (v) and
				cells ~ cells.old_.removed_at (j) and then
				(attached cells.old_ [j] as removed and then removed.is_wrapped and then
					removed.left = Void and then removed.right = Void and then removed.item = v)
		end

	wipe_out
			-- Remove all elements.
		do
			first_cell := Void
			last_cell := Void
			count_ := 0
			create cells
			create sequence
		ensure then
			empty_cells: cells.is_empty
			old_cells_wrapped: ∀ c: owns.old_ ¦ c.is_wrapped
			cells_exist: (old cells).non_void
			cells_linked: is_linked (old cells)
			items_unchanged: ∀ i: 1 |..| sequence.count.old_ ¦ (old sequence) [i] = (old cells) [i].item
			cells_last: old cells.count > 0 implies attached old last_cell as l and then l.right = Void
			cells_first: old cells.count > 0 implies attached old first_cell as f and then f.left = Void
		end

feature {V_CONTAINER, V_ITERATOR} -- Implementation

	first_cell: detachable V_DOUBLY_LINKABLE [G]
			-- First cell of the list.

	last_cell: detachable V_DOUBLY_LINKABLE [G]
			-- Last cell of the list.

	cell_at (i: INTEGER): V_DOUBLY_LINKABLE [G]
			-- Cell at position `i'.
		require
			valid_position: 1 <= i and i <= cells.count
			inv_only ("cells_domain", "cells_exist", "cells_first", "cells_last", "cells_linked", "count_definition")
			cells_closed: ∀ k: 1 |..| cells.count ¦ cells [k].closed
--			reads (Current, cells.range)
			reads (universe)
		local
			j: INTEGER
		do
			if i + i <= count_ then
				from
					j := 1
					Result := first_cell
				invariant
					1 <= j and j <= i
					Result = cells [j]
				until
					j = i
				loop
					if attached Result then
						Result := Result.right
					else
						check from_loop_invariant: False then end
					end
					j := j + 1
				end
			else
				from
					j := count_
					Result := last_cell
				invariant
					i <= j and j <= count_
					Result = cells [j]
				until
					j = i
				loop
					check cells [j - 1].inv end
					if attached Result then
						Result := Result.left
					else
						check from_loop_invariant: False then end
					end
					j := j - 1
				end
			end
			if not attached Result then
				check from_loop_invariant: False then end
			end
		ensure
			definition: Result = cells [i]
		end

	put_cell (v: G; c: V_DOUBLY_LINKABLE [G]; index_: INTEGER)
			-- Put `v' into `c' located at `index_'.
		require
			index_in_domain: cells.domain [index_]
			c_in_list: cells [index_] = c
			wrapped: is_wrapped
			observers_open: ∀ o: observers ¦ o.is_open
		do
			lemma_cells_distinct
			unwrap
			c.put (v)
			sequence := sequence.replaced_at (index_, v)
			wrap
		ensure
			sequence ~ old sequence.replaced_at (index_, v)
			cells ~ old cells
			wrapped: is_wrapped
			modify_model (["sequence"], Current)
		end

	extend_after (new, c: V_DOUBLY_LINKABLE [G]; index_: INTEGER)
			-- Add a new cell with value `v' after `c'.
		require
			within_cursor_capacity: sequence.count < {INTEGER}.max_value - 1
			wrapped: is_wrapped
			observers_open: ∀ o: observers ¦ o.is_open
			new_is_wrapped: new.is_wrapped

			new_not_in_list: not cells.has (new)
			index_in_domain: 1 <= index_ and index_ <= cells.count
			c_in_list: cells [index_] = c
			new_right_void: new.right = Void
			new_left_void: new.left = Void
		do
			lemma_cells_distinct
			unwrap
			check index_ < cells.count implies c.right = cells [index_ + 1] end

			if c.right = Void then
				last_cell := new
				c.connect_right (new)
			else
				c.insert_right (new, new)
			end
			count_ := count_ + 1
			cells := cells.extended_at (index_ + 1, new)
			sequence := sequence.extended_at (index_ + 1, new.item)
			wrap
		ensure
			sequence ~ old sequence.extended_at (index_ + 1, new.item)
			cells ~ old cells.extended_at (index_ + 1, new)
			wrapped: is_wrapped
			modify_model ("sequence", Current)
			modify (new)
		end

	remove_after (c: V_DOUBLY_LINKABLE [G]; index_: INTEGER)
			-- Remove the cell to the right of `c'.
		note
			split_invariants: "not_observer", "cells_domain", "sequence_implementation", "cells_linked", "cells_first", "cells_last", "A2"
		require
			valid_index: 1 <= index_ and index_ <= sequence.count - 1
			c_in_list: cells [index_] = c
			wrapped: is_wrapped
			observers_open: ∀ o: observers ¦ o.is_open
		do
			lemma_cells_distinct
			unwrap
			check c.right = cells [index_ + 1] end
			if attached c.right as r then
				check index_ + 1 < cells.count implies r.right = cells [index_ + 2] end
				if r.right = Void then
					last_cell := c
				end
				c.remove_right
			else
				check from_precondition: False then end
			end
			check split_here: True end
			count_ := count_ - 1
			cells := cells.removed_at (index_ + 1)
			sequence := sequence.removed_at (index_ + 1)
			check split_here: cells [index_] = c end
			check split_here: index_ < cells.count implies c.right = cells [index_ + 1] end
			wrap
			check split_here: True end
		ensure
			sequence ~ old sequence.removed_at (index_ + 1)
			cells ~ old cells.removed_at (index_ + 1)
			wrapped: is_wrapped
			modify_model ("sequence", Current)
			removed_cell_detached: attached (old cells) [index_ + 1] as removed and then
				removed.left = Void and then removed.right = Void and then removed.is_wrapped
			removed_item_preserved: attached (old cells) [index_ + 1] as former_cell implies
				former_cell.item = old (cells [index_ + 1].item)
		end

	merge_after (other: V_DOUBLY_LINKED_LIST [G]; c: detachable V_DOUBLY_LINKABLE [G]; index_: INTEGER)
			-- Merge `other' into `Current' after cell `c'. If `c' is `Void', merge to the front.
		require
			within_cursor_capacity: other.sequence.count <= {INTEGER}.max_value - 1 - sequence.count
			valid_index: 0 <= index_ and index_ <= cells.count
			c_void_if_before: (index_ = 0) = (c = Void)
			c_in_list_if_in_domain: 1 <= index_ implies cells [index_] = c
			other_not_current: other /= Current
			wrapped: is_wrapped
			other_wrapped: other.is_wrapped
			observers_open: ∀ o: observers ¦ o.is_open
			other_observers_open: ∀ o: other.observers ¦ o.is_open
		do
			other.lemma_merge_model
			if other.count_ > 0 then
				merge_nonempty_after (other, c, index_)
			else
				lemma_merge_model
				check split_here: other.cells.is_empty and other.sequence.is_empty end
				check split_here: cells ~ cells.front (index_) + cells.tail (index_ + 1) end
				check split_here: sequence ~ sequence.front (index_) + sequence.tail (index_ + 1) end
			end
		ensure
			wrapped: is_wrapped
			other_wrapped: other.is_wrapped
			sequence_effect: sequence = old (sequence.front (index_) + other.sequence + sequence.tail (index_ + 1))
			other_sequence_effect: other.sequence.is_empty
			cells_effect: cells = old (cells.front (index_) + other.cells + cells.tail (index_ + 1))
			modify_model ("sequence", [Current, other])
		end

	merge_nonempty_after (other: V_DOUBLY_LINKED_LIST [G]; c: detachable V_DOUBLY_LINKABLE [G]; index_: INTEGER)
			-- Transfer the cells of the nonempty `other' after `c'.
		note
			split_invariants: "not_observer", "bag_definition", "lower_definition", "count_definition",
				"cells_domain", "sequence_implementation", "cells_linked", "cells_first", "cells_last", "A2"
		require
			within_cursor_capacity: other.sequence.count <= {INTEGER}.max_value - 1 - sequence.count
			valid_index: 0 <= index_ and index_ <= cells.count
			c_void_if_before: (index_ = 0) = (c = Void)
			c_in_list_if_in_domain: 1 <= index_ implies cells [index_] = c
			other_not_current: other /= Current
			wrapped: is_wrapped
			other_wrapped: other.is_wrapped
			observers_open: ∀ o: observers ¦ o.is_open
			other_observers_open: ∀ o: other.observers ¦ o.is_open
			other_nonempty: not other.sequence.is_empty
		local
			other_first, other_last: V_DOUBLY_LINKABLE [G]
			other_count: INTEGER
			prefix, transferred, suffix: like cells
			prefix_values, transferred_values, suffix_values: like sequence
			original_ownership, transferred_ownership: like owns
		do
			other.lemma_merge_model
			check split_here: True end
			lemma_merge_model
			lemma_cells_distinct
			other.lemma_cells_distinct
			check split_here: True end

			other_first := other.first_cell
			other_last := other.last_cell
			if
				not attached other_first or else
				not attached other_last
			then
				check from_condition: False then end
			end
			other_count := other.count_
			prefix := cells.front (index_)
			transferred := other.cells
			suffix := cells.tail (index_ + 1)
			prefix_values := sequence.front (index_)
			transferred_values := other.sequence
			suffix_values := sequence.tail (index_ + 1)
			original_ownership := owns
			transferred_ownership := other.owns
			check split_here: ∀ x: original_ownership ¦ x.owner = Current end
			check split_here: ∀ x: transferred_ownership ¦ x.owner = other end
			check split_here: original_ownership.is_disjoint (transferred_ownership) end
			check split_here: is_linked (prefix) and is_linked (suffix) end
			prefix.lemma_concatenated_range (suffix)
			check split_here: cells ~ prefix + suffix end
			other.wipe_out
			check split_here: ∀ x: transferred_ownership ¦ x.is_wrapped end

			unwrap
			check split_here: ∀ x: original_ownership ¦ x.is_wrapped end
			if c = Void then
				if attached first_cell as f then
					other_last.connect_right (f)
				else
					last_cell := other_last
				end
				first_cell := other_first
				check split_here: ∀ x: original_ownership + transferred_ownership ¦ x.is_wrapped end
			else
				check index_ < cells.count implies c.right = cells [index_ + 1] end
				if attached c.right as next_cell then
					check split_here: index_ < cells.count end
					check split_here: original_ownership [c] and original_ownership [next_cell] end
					check split_here: not transferred.has (c) and not transferred.has (next_cell) end
					other_first.lemma_disjoint_segment (transferred, c, next_cell)
					check split_here: ∀ x: original_ownership + transferred_ownership ¦ x.is_wrapped end
					c.insert_right (other_first, other_last)
					check split_here: ∀ x: original_ownership ¦ x.is_wrapped end
					check split_here: ∀ x: transferred_ownership ¦ x.is_wrapped end
					check split_here: ∀ x: original_ownership + transferred_ownership ¦ x.is_wrapped end
				else
					last_cell := other_last
					c.connect_right (other_first)
					check split_here: ∀ x: original_ownership + transferred_ownership ¦ x.is_wrapped end
				end
			end
			check split_here: True end
			count_ := count_ + other_count
			lemma_linked_concatenation (prefix, transferred)
			lemma_linked_concatenation (prefix + transferred, suffix)
			prefix.lemma_concatenated_range (transferred)
			(prefix + transferred).lemma_concatenated_range (suffix)
			check split_here: (prefix + transferred + suffix).range ~ original_ownership + transferred_ownership end
			check split_here: ∀ i: 1 |..| prefix.count ¦ prefix_values [i] = prefix [i].item end
			check split_here: ∀ i: 1 |..| transferred.count ¦ transferred_values [i] = transferred [i].item end
			check split_here: ∀ i: 1 |..| suffix.count ¦ suffix_values [i] = suffix [i].item end
			lemma_concatenated_values (prefix, transferred, prefix_values, transferred_values)
			lemma_concatenated_values (prefix + transferred, suffix, prefix_values + transferred_values, suffix_values)
			cells := prefix + transferred + suffix
			sequence := prefix_values + transferred_values + suffix_values
			check split_here: inv_only ("sequence_implementation") end
			check split_here: inv_only ("cells_first") end
			check split_here: inv_only ("cells_last") end
			check split_here: ∀ x: cells.range ¦ x.is_wrapped end
			check split_here: True end
			wrap
			check split_here: True end
		ensure
			wrapped: is_wrapped
			other_wrapped: other.is_wrapped
			sequence_effect: sequence = old (sequence.front (index_) + other.sequence + sequence.tail (index_ + 1))
			other_sequence_effect: other.sequence.is_empty
			cells_effect: cells = old (cells.front (index_) + other.cells + cells.tail (index_ + 1))
			modify_model ("sequence", [Current, other])
		end

feature {NONE} -- Implementation

	reverse_step (head: like first_cell; rest: attached like first_cell; next: like first_cell)
			-- One step of list reversal, where
			-- `head' is the head of the already reversed statement,
			-- `rest' is the head of the rest of the list,
			-- `next' is `rest.right'.
		require
			head /= rest
			head /= Void implies
				head.is_open and
				head.inv_without ("left_consistent") and
				head.left = rest and
				head.right /= rest
			rest.is_open
			rest.inv_without ("left_consistent")
			rest.left = head
			next = rest.right
			next /= Void implies next.is_wrapped
		do
			if next /= Void then
				next.unwrap
			end
			rest.put_right (head)
			rest.put_left (next)
			if head /= Void then
				head.wrap
			end
		ensure
			head /= Void implies head.is_wrapped
			rest.is_open
			rest.inv_without ("left_consistent")
			rest.right = head
			rest.left = next
			next /= Void implies next.is_open and next.inv_without ("left_consistent")
			modify_field ("closed",
					if attached head as c then create {MML_SET [ANY]}.singleton (c) else create {MML_SET [ANY]} end +
					if attached next as c then create {MML_SET [ANY]}.singleton (c) else create {MML_SET [ANY]} end)
			modify_model (["left", "right", "subjects", "observers"], rest)
		end

feature -- Specificaton


	cells: MML_SEQUENCE [V_DOUBLY_LINKABLE [G]]
			-- Sequence of linakble cells.
		note
			status: ghost
		attribute
			check is_executable: False then end
		end

feature {V_DOUBLY_LINKED_LIST, V_DOUBLY_LINKED_LIST_ITERATOR} -- Specificaton

	lemma_cells_distinct
			-- All cells in `cells' are distinct.
		note
			status: lemma
		require
			closed
		do
			check inv_only ("cells_domain", "cells_exist", "cells_linked", "cells_last") end
			if cells.count > 0 then
				lemma_cells_distinct_from (1)
			end
		ensure
			cells_distinct: cells.no_duplicates
		end

	lemma_cells_distinct_from (i: INTEGER)
			-- All cells in `cells' starting from `i' are distinct.
		note
			status: lemma
		require
			in_bounds: 1 <= i and i <= cells.count
			inv_only ("cells_domain", "cells_exist", "cells_linked", "cells_last")
			decreases (cells.count - i)
		do
			if i /= cells.count then
				lemma_cells_distinct_from (i + 1)
				check cells [i].right = cells [i + 1] end
				check ∀ j: (i + 1) |..| (cells.count - 1) ¦ cells [j].right = cells [j + 1] end
			end
		ensure
			cells_distinct: ∀ j: i |..| cells.count ¦
					∀ k: i |..| cells.count ¦
						j < k implies cells [j] /= cells [k]
		end

	is_linked (cs: like cells): BOOLEAN
			-- Are adjacent cells of `cs' linked to each other?
		note
			status: ghost, functional, static
		require
			cs.non_void
			reads_field ("right", cs.front (cs.count - 1))
		do
			Result := ∀ i: 1 |..| (cs.count - 1) ¦ cs [i].right = cs [i + 1]
		end

	lemma_merge_model
			-- Expose the list model needed to transfer cells to another list.
		note
			status: lemma
		require
			wrapped: is_wrapped
		do
			check inv end
		ensure
			shape: inv_only ("count_definition", "cells_domain", "first_cell_empty", "cells_first", "cells_last")
			ownership: inv_only ("owns_definition", "cells_exist")
			content: inv_only ("cells_linked", "sequence_implementation")
		end

	lemma_linked_concatenation (first_part, second_part: like cells)
			-- Joined segments form a linked sequence.
		note
			status: lemma
		require
			first_cells_exist: first_part.non_void
			second_cells_exist: second_part.non_void
			first_linked: is_linked (first_part)
			second_linked: is_linked (second_part)
			adjacent: not first_part.is_empty and not second_part.is_empty implies
				first_part.last.right = second_part.first
		do
		ensure
			combined_linked: is_linked (first_part + second_part)
		end

invariant
	stores_link_cells: has_link_cells
	releases_removed_links: releases_link_cells
	cells_domain: sequence.count = cells.count
	first_cell_empty: cells.is_empty = (first_cell = Void)
	last_cell_empty: cells.is_empty = (last_cell = Void)
	owns_definition: owns = cells.range
	cells_exist: cells.non_void
	sequence_implementation: ∀ i: 1 |..| cells.count ¦ sequence [i] = cells [i].item
	cells_linked: is_linked (cells)
	cells_first: cells.count > 0 implies attached first_cell as c and then c = cells.first and then c.left = Void
	cells_last: cells.count > 0 implies attached last_cell as c and then c = cells.last and then c.right = Void

note
	explicit: observers
	date: "$Date$"
	revision: "$Revision$"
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
