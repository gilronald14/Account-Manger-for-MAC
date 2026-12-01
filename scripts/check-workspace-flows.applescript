-- Hosted GUI interaction coverage for REA workspace flows.
-- Drives the packaged app through System Events accessibility.
-- Every flow reports a named failure so CI logs identify the broken step.

on matchingElement(processRef, identifier, labelText)
	tell application "System Events"
		repeat with windowRef in windows of processRef
			set elements to entire contents of windowRef
			repeat with elementRef in elements
				try
					if value of attribute "AXIdentifier" of elementRef is identifier then return contents of elementRef
				end try
				if labelText is not "" then
					try
						if value of attribute "AXTitle" of elementRef is labelText then return contents of elementRef
					end try
					try
						if value of attribute "AXDescription" of elementRef is labelText then return contents of elementRef
					end try
				end if
			end repeat
		end repeat
	end tell
	return missing value
end matchingElement

on waitForElement(processRef, identifier, labelText, tries)
	repeat tries times
		set found to my matchingElement(processRef, identifier, labelText)
		if found is not missing value then return found
		delay 0.3
	end repeat
	return missing value
end waitForElement

on containsText(processRef, needle)
	tell application "System Events"
		repeat with windowRef in windows of processRef
			set elements to entire contents of windowRef
			repeat with elementRef in elements
				try
					if value of attribute "AXValue" of elementRef contains needle then return true
				end try
				try
					if value of attribute "AXTitle" of elementRef contains needle then return true
				end try
			end repeat
		end repeat
	end tell
	return false
end containsText

on waitUntilText(processRef, needle, tries)
	repeat tries times
		if my containsText(processRef, needle) then return true
		delay 0.3
	end repeat
	return false
end waitUntilText

on waitUntilAbsent(processRef, needle, tries)
	repeat tries times
		if not my containsText(processRef, needle) then return true
		delay 0.3
	end repeat
	return false
end waitUntilAbsent

on identifierAbsent(processRef, identifier, tries)
	repeat tries times
		if my matchingElement(processRef, identifier, "") is missing value then return true
		delay 0.3
	end repeat
	return false
end identifierAbsent

on visibleTexts(processRef)
	set foundTexts to ""
	tell application "System Events"
		repeat with windowRef in windows of processRef
			set elements to entire contents of windowRef
			repeat with elementRef in elements
				try
					if role of elementRef is "AXStaticText" then
						set textValue to value of attribute "AXValue" of elementRef
						if textValue is not "" and textValue is not missing value then set foundTexts to foundTexts & " | " & textValue
					end if
				end try
			end repeat
		end repeat
	end tell
	return foundTexts
end visibleTexts

on buttonTitles(processRef)
	set foundTitles to ""
	tell application "System Events"
		repeat with windowRef in windows of processRef
			set elements to entire contents of windowRef
			repeat with elementRef in elements
				try
					if role of elementRef is "AXButton" then
						set buttonTitle to ""
						try
							set buttonTitle to value of attribute "AXTitle" of elementRef
						end try
						if buttonTitle is "" or buttonTitle is missing value then
							try
								set buttonTitle to title of elementRef
							end try
						end if
						if buttonTitle is not "" and buttonTitle is not missing value then set foundTitles to foundTitles & " [" & buttonTitle & "]"
					end if
				end try
			end repeat
		end repeat
	end tell
	return foundTitles
end buttonTitles

on findDialogButton(processRef, buttonLabel)
	tell application "System Events"
		repeat with windowRef in windows of processRef
			set elements to entire contents of windowRef
			repeat with elementRef in elements
				try
					if (role of elementRef is "AXButton") and (value of attribute "AXTitle" of elementRef is buttonLabel) then return contents of elementRef
				end try
				try
					if (role of elementRef is "AXButton") and (title of elementRef is buttonLabel) then return contents of elementRef
				end try
			end repeat
		end repeat
	end tell
	return missing value
end findDialogButton

on waitForDialogButton(processRef, buttonLabel, tries)
	repeat tries times
		set found to my findDialogButton(processRef, buttonLabel)
		if found is not missing value then return found
		delay 0.3
	end repeat
	return missing value
end waitForDialogButton

on pressDialogButton(processRef, buttonLabel, tries)
	set found to my waitForDialogButton(processRef, buttonLabel, tries)
	if found is missing value then error "button " & buttonLabel & " was unavailable"
	tell application "System Events" to perform action "AXPress" of found
end pressDialogButton

on closeButtonOf(windowRef)
	tell application "System Events"
		repeat with b in buttons of windowRef
			try
				if subrole of b is "AXCloseButton" then return contents of b
			end try
		end repeat
	end tell
	return missing value
end closeButtonOf

on windowHasIdentifier(processRef, windowRef, identifier)
	tell application "System Events"
		set elements to entire contents of windowRef
		repeat with elementRef in elements
			try
				if value of attribute "AXIdentifier" of elementRef is identifier then return true
			end try
		end repeat
	end tell
	return false
end windowHasIdentifier

on windowCountDropsTo(processRef, targetCount, tries)
	repeat tries times
		tell application "System Events"
			try
				if (count of windows of processRef) is targetCount then return true
			end try
		end tell
		delay 0.3
	end repeat
	return false
end windowCountDropsTo

on findTextElement(processRef, needle)
	tell application "System Events"
		repeat with windowRef in windows of processRef
			set elements to entire contents of windowRef
			repeat with elementRef in elements
				try
					if (role of elementRef is "AXStaticText") and (value of attribute "AXValue" of elementRef is needle) then return contents of elementRef
				end try
			end repeat
		end repeat
	end tell
	return missing value
end findTextElement

on selectProfileRow(processRef, needle, verifyButton)
	set textRef to my findTextElement(processRef, needle)
	if textRef is missing value then return false
	tell application "System Events"
		set rowElement to contents of textRef
		set rowRole to ""
		repeat 10 times
			try
				set rowRole to role of rowElement
			end try
			if rowRole is "AXRow" then exit repeat
			set parentOk to true
			try
				set rowElement to value of attribute "AXParent" of rowElement
			on error
				set parentOk to false
			end try
			if not parentOk then exit repeat
		end repeat
		log "Hosted profile selection target ancestor role: " & rowRole
		set containerRef to missing value
		if rowRole is "AXRow" then
			set containerRef to rowElement
			set containerRole to ""
			repeat 10 times
				try
					set containerRole to role of containerRef
				end try
				if containerRole is "AXOutline" or containerRole is "AXTable" then exit repeat
				set parentOk to true
				try
					set containerRef to value of attribute "AXParent" of containerRef
				on error
					set parentOk to false
				end try
				if not parentOk then exit repeat
			end repeat
			if not (containerRole is "AXOutline" or containerRole is "AXTable") then set containerRef to missing value
		end if
		if containerRef is not missing value then
			try
				set value of attribute "AXSelectedRows" of containerRef to {rowElement}
			end try
			if my targetSelected(rowElement, verifyButton) then return true
		end if
		try
			set value of attribute "AXSelected" of rowElement to true
		end try
		if my targetSelected(rowElement, verifyButton) then return true
		try
			perform action "AXPress" of rowElement
		end try
		if my targetSelected(rowElement, verifyButton) then return true
		try
			perform action "AXPress" of textRef
		end try
		if my targetSelected(rowElement, verifyButton) then return true
		if containerRef is not missing value then
			try
				set focused of containerRef to true
			end try
			delay 0.4
			key code 125
			delay 0.5
			key code 125
			delay 0.5
			if my targetSelected(rowElement, verifyButton) then return true
		end if
	end tell
	return false
end selectProfileRow

on targetSelected(rowElement, verifyButton)
	tell application "System Events"
		try
			if (value of attribute "AXSelected" of rowElement) is true then return my verifyEnabled(verifyButton)
		end try
	end tell
	return false
end targetSelected

on verifyEnabled(verifyButton)
	if verifyButton is missing value then return false
	repeat 4 times
		tell application "System Events"
			try
				if (value of attribute "AXEnabled" of verifyButton) is true then return true
			end try
		end tell
		delay 0.4
	end repeat
	return false
end verifyEnabled

on pressMenuItem(processRef, menuIdentifier, menuLabel, itemLabel)
	set menuButton to my waitForElement(processRef, menuIdentifier, menuLabel, 10)
	if menuButton is missing value then error "menu " & menuIdentifier & " was unavailable"
	tell application "System Events"
		perform action "AXPress" of menuButton
		delay 0.4
		set targetItem to missing value
		repeat 10 times
			try
				set targetItem to menu item itemLabel of menu 1 of menuButton
				exit repeat
			end try
			delay 0.3
		end repeat
		if targetItem is missing value then error "menu item " & itemLabel & " was not found in " & menuIdentifier
		perform action "AXPress" of targetItem
	end tell
end pressMenuItem

on setFieldValue(processRef, identifier, fieldValue, tries)
	set fieldRef to my waitForElement(processRef, identifier, "", tries)
	if fieldRef is missing value then error "field " & identifier & " was unavailable"
	tell application "System Events"
		set frontmost of processRef to true
		delay 0.3
		set focused of fieldRef to true
		delay 0.3
		keystroke "a" using command down
		delay 0.2
		keystroke fieldValue
		delay 0.3
		try
			set value of attribute "AXValue" of fieldRef to fieldValue
		end try
		delay 0.2
		set readBack to "?"
		try
			set readBack to value of attribute "AXValue" of fieldRef
		end try
	end tell
	if readBack is not fieldValue then error "field " & identifier & " holds <" & readBack & "> instead of <" & fieldValue & ">"
end setFieldValue

on clearField(processRef, identifier, tries)
	set fieldRef to my waitForElement(processRef, identifier, "", tries)
	if fieldRef is missing value then error "field " & identifier & " was unavailable"
	tell application "System Events"
		set frontmost of processRef to true
		delay 0.3
		set focused of fieldRef to true
		delay 0.3
		keystroke "a" using command down
		delay 0.2
		key code 51
		delay 0.3
	end tell
end clearField

on pressIdentifier(processRef, identifier, buttonLabel, tries)
	set controlRef to my waitForElement(processRef, identifier, buttonLabel, tries)
	if controlRef is missing value then error "control " & identifier & " was unavailable"
	tell application "System Events" to perform action "AXPress" of controlRef
end pressIdentifier

on expandProfileDetails(processRef)
	if (my matchingElement(processRef, "profile-description", "")) is not missing value then return
	tell application "System Events"
		repeat with windowRef in windows of processRef
			repeat with elementRef in (entire contents of windowRef)
				try
					if role of elementRef is "AXDisclosureTriangle" then
						perform action "AXPress" of elementRef
						return
					end if
				end try
			end repeat
		end repeat
	end tell
	error "flow=description-edit: profile details disclosure unavailable"
end expandProfileDetails

on verifyMaskState(processRef, expectedValue)
	set toggleRef to my waitForElement(processRef, "hide-usernames", "Hide Usernames", 12)
	if toggleRef is missing value then return false
	tell application "System Events" to return ((value of attribute "AXValue" of toggleRef) as integer) is expectedValue
end verifyMaskState

on run argv
	set appPID to item 1 of argv as integer
	tell application "System Events" to set testProcess to first application process whose unix id is appPID
	tell application "System Events" to set frontmost of testProcess to true
	delay 0.6
	if (count of argv) > 1 and item 2 of argv is "persistence" then
		if not (my waitUntilText(testProcess, "GUI Smoke Alias", 20)) then error "flow=restart: saved profile missing after restart"
		if not (my waitUntilText(testProcess, "GUI Renamed Favorite", 20)) then error "flow=restart: saved favorite missing after restart"
		if not (my verifyMaskState(testProcess, 1)) then error "flow=restart: username masking preference did not persist"
		my pressIdentifier(testProcess, "hide-usernames", "Hide Usernames", 12)
		if not (my verifyMaskState(testProcess, 0)) then error "flow=restart: username masking preference did not reset"
		if not (my waitUntilText(testProcess, "GUI Recovered Account", 12)) then error "flow=restart: recovered profile missing"
		if not (my waitUntilText(testProcess, "GUI Recovered Favorite", 12)) then error "flow=restart: recovered favorite missing"
		return "Hosted GUI restart restored the saved profile, favorite, and username masking preference."
	end if

	-- Flow 1: create a local profile through the Add Profile menu and its sheet.
	my pressMenuItem(testProcess, "add-profile-menu", "Add Profile", "Create Local Profile")
	my setFieldValue(testProcess, "entry-first-field", "guismokeprofile", 12)
	my setFieldValue(testProcess, "entry-second-field", "GUI Smoke Alias", 12)
	my pressIdentifier(testProcess, "entry-save-button", "Save", 12)
	if not (my identifierAbsent(testProcess, "entry-save-button", 16)) then
		error "flow=profile-create: sheet remained after save; visible texts:" & my visibleTexts(testProcess)
	end if
	if not (my waitUntilText(testProcess, "GUI Smoke Alias", 16)) then error "flow=profile-create: created profile with alias did not appear in the workspace"

	-- Duplicates are rejected by the actual editor without replacing the saved alias.
	my pressMenuItem(testProcess, "add-profile-menu", "Add Profile", "Create Local Profile")
	my setFieldValue(testProcess, "entry-first-field", "GUISMOKEPROFILE", 12)
	my pressIdentifier(testProcess, "entry-save-button", "Save", 12)
	if (my waitForElement(testProcess, "editor-error", "", 16)) is missing value then error "flow=duplicate-profile: expected inline validation"
	my pressIdentifier(testProcess, "entry-cancel-button", "Cancel", 12)
	if not (my identifierAbsent(testProcess, "entry-save-button", 16)) then error "flow=duplicate-profile: editor did not close"
	if not (my waitUntilText(testProcess, "GUI Smoke Alias", 10)) then error "flow=duplicate-profile: existing alias changed"

	-- A malformed destination is rejected before a valid public place is saved.
	my pressIdentifier(testProcess, "add-experience-button", "Add Experience", 12)
	my setFieldValue(testProcess, "entry-first-field", "bad-destination", 12)
	my setFieldValue(testProcess, "entry-second-field", "GUI Smoke Favorite", 12)
	my pressIdentifier(testProcess, "entry-save-button", "Save", 12)
	if (my waitForElement(testProcess, "editor-error", "", 16)) is missing value then error "flow=favorite-validation: expected inline validation"
	my setFieldValue(testProcess, "entry-first-field", "12345", 12)
	my pressIdentifier(testProcess, "entry-save-button", "Save", 12)
	if not (my identifierAbsent(testProcess, "entry-save-button", 16)) then error "flow=favorite-create: editor did not close"
	if not (my waitUntilText(testProcess, "GUI Smoke Favorite", 16)) then error "flow=favorite-create: saved favorite missing"

	-- Rename the saved favorite in place.
	my pressMenuItem(testProcess, "experience-actions", "Experience Actions", "Rename Favorite")
	my setFieldValue(testProcess, "entry-second-field", "GUI Renamed Favorite", 12)
	my pressIdentifier(testProcess, "entry-save-button", "Save", 12)
	if not (my identifierAbsent(testProcess, "entry-save-button", 16)) then error "flow=favorite-rename: editor did not close"
	if not (my waitUntilText(testProcess, "GUI Renamed Favorite", 16)) then error "flow=favorite-rename: renamed favorite missing"
	if not (my waitUntilAbsent(testProcess, "GUI Smoke Favorite", 8)) then error "flow=favorite-rename: old name remained"

	-- Enter a fictional invalid invitation, then correct the input and cancel.
	my pressIdentifier(testProcess, "open-private-invitation", "Open Private Server Link", 12)
	set invitationField to my waitForElement(testProcess, "private-invitation", "", 12)
	if invitationField is missing value then error "flow=invitation-validation: field unavailable"
	tell application "System Events"
		set focused of invitationField to true
		delay 0.3
		keystroke "fictional-invalid-invitation"
	end tell
	my pressIdentifier(testProcess, "submit-private-invitation", "Open on Roblox", 12)
	if (my waitForElement(testProcess, "invalid-private-invitation", "", 12)) is missing value then error "flow=invitation-validation: inline error missing"
	tell application "System Events"
		set focused of invitationField to true
		delay 0.3
		keystroke "a" using command down
		keystroke "fictional-correction"
	end tell
	if not (my identifierAbsent(testProcess, "invalid-private-invitation", 12)) then error "flow=invitation-correction: inline error did not clear"
	set cancelInvitation to my waitForElement(testProcess, "cancel-private-invitation", "", 12)
	if cancelInvitation is missing value then error "flow=invitation-correction: cancel unavailable"
	tell application "System Events" to perform action "AXPress" of cancelInvitation
	if not (my identifierAbsent(testProcess, "private-invitation", 12)) then error "flow=invitation-correction: sheet did not close"

	-- Flow 2: create a second profile assigned to a new group.
	my pressMenuItem(testProcess, "add-profile-menu", "Add Profile", "Create Local Profile")
	my setFieldValue(testProcess, "entry-first-field", "guismokesecond", 12)
	my setFieldValue(testProcess, "entry-group-field", "guismokegroup", 12)
	my pressIdentifier(testProcess, "entry-save-button", "Save", 12)
	if not (my identifierAbsent(testProcess, "entry-save-button", 16)) then
		error "flow=group-create: sheet remained after save; visible texts:" & my visibleTexts(testProcess)
	end if
	if not (my waitUntilText(testProcess, "guismokesecond", 24)) then error "flow=group-create: grouped profile row did not appear"
	set editButton to my waitForElement(testProcess, "profile-edit-button", "Edit", 10)
	if editButton is missing value then error "flow=group-create: Edit button unavailable"
	if my selectProfileRow(testProcess, "guismokesecond", editButton) then
		tell application "System Events" to perform action "AXPress" of editButton
		set groupField to my waitForElement(testProcess, "entry-group-field", "", 12)
		if groupField is missing value then error "flow=group-create: editor group field unavailable"
		tell application "System Events" to set savedGroup to value of attribute "AXValue" of groupField
		if savedGroup is not "guismokegroup" then error "flow=group-create: editor shows group <" & savedGroup & "> instead of guismokegroup"
		my pressIdentifier(testProcess, "entry-cancel-button", "Cancel", 12)
		if not (my identifierAbsent(testProcess, "entry-group-field", 16)) then error "flow=group-create: editor sheet did not close after cancel"
	else
		log "Hosted GUI editor round-trip: NOT RUN (row selection is not drivable through accessibility on this runner)."
	end if

	-- Flow 3: search filtering narrows the list and restores it after clearing.
	my setFieldValue(testProcess, "profile-search", "guismokesecond", 10)
	if not (my waitUntilAbsent(testProcess, "GUI Smoke Alias", 14)) then error "flow=search-filter: list did not filter to the searched profile"
	if not (my waitUntilText(testProcess, "guismokesecond", 6)) then error "flow=search-filter: searched profile missing after filtering"
	my clearField(testProcess, "profile-search", 10)
	if not (my waitUntilText(testProcess, "GUI Smoke Alias", 14)) then error "flow=search-filter: list did not restore after clearing search"

	-- Flow 4: username masking toggles on and back off.
	set maskToggle to my waitForElement(testProcess, "hide-usernames", "Hide Usernames", 10)
	if maskToggle is missing value then error "flow=username-masking: toggle unavailable"
	tell application "System Events"
		set maskBefore to value of attribute "AXValue" of maskToggle
		perform action "AXPress" of maskToggle
	end tell
	delay 0.5
	tell application "System Events" to set maskAfter to value of attribute "AXValue" of maskToggle
	if maskAfter is maskBefore then error "flow=username-masking: toggle value did not change"
	my setFieldValue(testProcess, "profile-search", "guismokeprofile", 10)
	if not (my waitUntilAbsent(testProcess, "GUI Smoke Alias", 14)) then error "flow=username-masking: username search still matched while masked"
	my clearField(testProcess, "profile-search", 10)
	tell application "System Events" to perform action "AXPress" of maskToggle
	delay 0.5
	tell application "System Events" to set maskRestored to value of attribute "AXValue" of maskToggle
	if maskRestored is not maskBefore then error "flow=username-masking: toggle did not restore"
	my setFieldValue(testProcess, "profile-search", "guismokeprofile", 10)
	if not (my waitUntilText(testProcess, "GUI Smoke Alias", 14)) then error "flow=username-masking: username search did not return after unmasking"
	my clearField(testProcess, "profile-search", 10)

	-- Flow 5: backup export shows its confirmation dialog and cancels cleanly.
	my pressMenuItem(testProcess, "backup-menu", "Backup", "Export Organizer Backup")
	if not (my waitUntilText(testProcess, "Export local data?", 14)) then error "flow=backup-export-dialog: export confirmation did not appear"
	delay 0.4
	tell application "System Events" to key code 53
	if not (my waitUntilAbsent(testProcess, "Export local data?", 14)) then error "flow=backup-export-dialog: dialog did not dismiss after cancel"

	-- Recover a hosted fixture through the same native file picker as a user.
	my pressMenuItem(testProcess, "backup-menu", "Backup", "Import Organizer Backup")
	delay 0.7
	tell application "System Events"
		set frontmost of testProcess to true
		repeat with windowRef in windows of testProcess
			try
				if (count of sheets of windowRef) > 0 then click sheet 1 of windowRef
			end try
		end repeat
		delay 0.5
		keystroke "g" using {command down, shift down}
		delay 0.8
		keystroke "a" using command down
		set the clipboard to item 2 of argv
		keystroke "v" using command down
		delay 0.7
		key code 36
		delay 1
	end tell
	set openButton to my waitForDialogButton(testProcess, "Open", 12)
	if openButton is missing value then error "flow=backup-recovery: picker Open button missing"
	tell application "System Events"
		if not enabled of openButton then error "flow=backup-recovery: fixture was not selected"
		perform action "AXPress" of openButton
	end tell
	if not (my waitUntilText(testProcess, "GUI Recovered Account", 20)) then error "flow=backup-recovery: imported profile missing"
	if not (my waitUntilText(testProcess, "GUI Recovered Favorite", 12)) then error "flow=backup-recovery: imported favorite missing"
	if not (my waitUntilText(testProcess, "GUI Smoke Alias", 12)) then error "flow=backup-recovery: previous profile missing"

	-- Flow 6: the Settings window opens and closes.
	tell application "System Events"
		set frontmost of testProcess to true
		delay 0.4
		set beforeCount to count of windows of testProcess
		keystroke "," using command down
	end tell
	set opened to false
	repeat 14 times
		delay 0.3
		tell application "System Events"
			try
				if (count of windows of testProcess) > beforeCount then
					set opened to true
					exit repeat
				end if
			end try
		end tell
	end repeat
	if not opened then error "flow=settings: settings window did not open"
	set settingsWindow to missing value
	repeat 10 times
		tell application "System Events"
			repeat with w in windows of testProcess
				if not (my windowHasIdentifier(testProcess, contents of w, "profile-list")) then
					set settingsWindow to contents of w
					exit repeat
				end if
			end repeat
		end tell
		if settingsWindow is not missing value then exit repeat
		delay 0.3
	end repeat
	if settingsWindow is missing value then error "flow=settings: could not identify the settings window"
	set closeRef to my closeButtonOf(settingsWindow)
	if closeRef is missing value then error "flow=settings: close button unavailable"
	tell application "System Events" to perform action "AXPress" of closeRef
	if not (my windowCountDropsTo(testProcess, beforeCount, 14)) then error "flow=settings: settings window did not close"

	-- Flow 7: the browser menu lists official destinations and closes without launching anything.
	set robloxMenu to my waitForElement(testProcess, "roblox-browser-menu", "Open Roblox", 10)
	if robloxMenu is missing value then error "flow=browser-menu: Open Roblox menu unavailable"
	tell application "System Events"
		perform action "AXPress" of robloxMenu
		delay 0.5
		if not (exists menu item "Sign In" of menu 1 of robloxMenu) then error "flow=browser-menu: Sign In item missing"
		key code 53
		delay 0.4
		if exists menu 1 of robloxMenu then error "flow=browser-menu: menu did not close"
	end tell

	-- Save an alias edit on the selected row before removing the same profile.
	set editButton to my waitForElement(testProcess, "profile-edit-button", "Edit", 10)
	if not (my selectProfileRow(testProcess, "guismokesecond", editButton)) then error "flow=profile-edit: could not select the target row"
	my pressIdentifier(testProcess, "profile-edit-button", "Edit", 10)
	my setFieldValue(testProcess, "entry-second-field", "GUI Edited Profile", 12)
	my expandProfileDetails(testProcess)
	my setFieldValue(testProcess, "profile-description", "GUI saved description", 12)
	my pressIdentifier(testProcess, "entry-save-button", "Save", 12)
	if not (my identifierAbsent(testProcess, "entry-save-button", 16)) then error "flow=profile-edit: editor did not close"
	if not (my waitUntilText(testProcess, "GUI Edited Profile", 16)) then error "flow=profile-edit: edited alias did not appear"

	-- Reopen the profile and read the actual persisted description.
	my pressIdentifier(testProcess, "profile-edit-button", "Edit", 10)
	my expandProfileDetails(testProcess)
	set descriptionField to my waitForElement(testProcess, "profile-description", "", 12)
	tell application "System Events" to set storedDescription to value of attribute "AXValue" of descriptionField
	if storedDescription is not "GUI saved description" then error "flow=description-edit: description did not persist"
	my pressIdentifier(testProcess, "entry-cancel-button", "Cancel", 12)

	-- Flow 8: select a profile row and remove it after confirmation.
	set removeButton to my waitForElement(testProcess, "profile-remove-button", "Remove", 10)
	if removeButton is missing value then error "flow=profile-removal: Remove button unavailable"
	if my selectProfileRow(testProcess, "GUI Edited Profile", removeButton) then
		tell application "System Events" to perform action "AXPress" of removeButton
		set confirmButton to my waitForElement(testProcess, "confirm-remove-profiles", "Remove Profiles", 12)
		if confirmButton is missing value then error "flow=profile-removal: removal confirmation did not appear"
		tell application "System Events" to perform action "AXPress" of confirmButton
		if not (my waitUntilAbsent(testProcess, "GUI Edited Profile", 16)) then error "flow=profile-removal: profile remained after removal"
		if not (my waitUntilText(testProcess, "GUI Smoke Alias", 10)) then error "flow=profile-removal: the wrong profile was removed"
	else
		error "flow=profile-removal: could not verify target row selection"
	end if

	-- Leave a known preference enabled for the separate restart process.
	if not (my verifyMaskState(testProcess, 0)) then error "flow=settings-persistence: unexpected initial masking value"
	my pressIdentifier(testProcess, "hide-usernames", "Hide Usernames", 12)
	if not (my verifyMaskState(testProcess, 1)) then error "flow=settings-persistence: masking did not turn on"

	return "Hosted workspace GUI flows passed: profile create and edit, confirmed removal, duplicate rejection, favorite validation, creation and rename, invitation correction, group assign, search filter, username masking, backup dialog and recovery, settings, browser menu."
end run
