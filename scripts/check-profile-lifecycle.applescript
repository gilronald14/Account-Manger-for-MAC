-- Combined with the existing shared workspace accessibility helpers by the hosted diagnostic.
on lifecycleField(processRef, prefixText, ordinal)
    tell application "System Events"
        set matches to {}
        repeat with w in windows of processRef
            set windowNodes to entire contents of w
            repeat with node in windowNodes
                try
                    if (value of attribute "AXIdentifier" of node as text) starts with prefixText then set end of matches to contents of node
                end try
            end repeat
        end repeat
    end tell
    if (count of matches) < ordinal then error "Custom field control missing: " & prefixText
    return item ordinal of matches
end lifecycleField

on nativeValue(processRef, node, newValue)
    tell application "System Events"
        set frontmost of processRef to true
        set focused of node to true
        delay 0.3
        click node
        delay 0.2
        keystroke "a" using command down
        key code 51
        set the clipboard to newValue
        keystroke "v" using command down
        delay 0.3
        if (value of attribute "AXValue" of node as text) is not newValue then error "Native input did not update"
    end tell
end nativeValue

on lifecycleInput(processRef, identifier, newValue)
    set node to my waitForElement(processRef, identifier, "", 12)
    if node is missing value then error "Input missing: " & identifier
    my nativeValue(processRef, node, newValue)
end lifecycleInput

on details(processRef)
    repeat 12 times
        if (my matchingElement(processRef, "profile-description", "")) is not missing value then return
        set disclosureRef to missing value
        tell application "System Events"
            repeat with w in windows of processRef
                set windowNodes to entire contents of w
            repeat with node in windowNodes
                    try
                        if role of node is "AXDisclosureTriangle" then set disclosureRef to contents of node
                    end try
                end repeat
            end repeat
            if disclosureRef is not missing value then perform action "AXPress" of disclosureRef
        end tell
        if disclosureRef is not missing value then
            if (my waitForElement(processRef, "profile-description", "", 12)) is not missing value then return
            error "Profile details did not expand"
        end if
        delay 0.3
    end repeat
    error "Profile details disclosure missing: " & my visibleTexts(processRef)
end details

on saveEditor(processRef)
    my pressIdentifier(processRef, "entry-save-button", "Save", 12)
    if not (my identifierAbsent(processRef, "entry-save-button", 12)) then error "Valid editor did not close: " & my visibleTexts(processRef)
end saveEditor

on createProfile(processRef, usernameText, labelText, groupText)
    my pressMenuItem(processRef, "add-profile-menu", "Add Profile", "Create Local Profile")
    my lifecycleInput(processRef, "entry-first-field", usernameText)
    my lifecycleInput(processRef, "entry-second-field", labelText)
    my lifecycleInput(processRef, "entry-group-field", groupText)
    my saveEditor(processRef)
    if not (my waitUntilText(processRef, labelText, 12)) then error "Created profile missing"
end createProfile

on editProfile(processRef, titleText)
    set editButton to my waitForElement(processRef, "profile-edit-button", "Edit", 12)
    if not (my selectProfileRow(processRef, titleText, editButton)) then error "Profile selection failed"
    my pressIdentifier(processRef, "profile-edit-button", "Edit", 12)
    if (my waitForElement(processRef, "entry-first-field", "", 12)) is missing value then error "Profile editor did not open"
    delay 0.3
end editProfile

on verifyField(processRef, expectedName, expectedValue)
    set nameNode to my lifecycleField(processRef, "custom-field-name-", 1)
    set valueNode to my lifecycleField(processRef, "custom-field-value-", 1)
    tell application "System Events"
        if (value of attribute "AXValue" of nameNode as text) is not expectedName then error "Custom field name changed"
        if (value of attribute "AXValue" of valueNode as text) is not expectedValue then error "Custom field value changed"
    end tell
end verifyField

on groupAction(processRef, groupName, actionName)
    set header to my waitForElement(processRef, "group-header-" & groupName, "", 12)
    if header is missing value then error "Group header missing"
    tell application "System Events"
        perform action "AXShowMenu" of header
        delay 0.5
        set actionRef to missing value
        repeat 12 times
            try
                set actionRef to menu item actionName of menu 1 of processRef
            end try
            if actionRef is missing value then
                try
                    set actionRef to menu item actionName of menu 1 of header
                end try
            end if
            if actionRef is missing value then
                set processNodes to entire contents of processRef
                repeat with node in processNodes
                    try
                        if role of node is "AXMenuItem" and name of node is actionName then set actionRef to contents of node
                    end try
                end repeat
            end if
            if actionRef is not missing value then exit repeat
            delay 0.3
        end repeat
        if actionRef is missing value then error "Group action missing: " & actionName
        perform action "AXPress" of actionRef
    end tell
end groupAction

on createGroup(processRef, groupName)
    my pressMenuItem(processRef, "order-menu", "Order", "Add Group")
    my lifecycleInput(processRef, "entry-first-field", groupName)
    my saveEditor(processRef)
    if (my waitForElement(processRef, "group-header-" & groupName, "", 12)) is missing value then error "Empty group missing"
end createGroup

on describeFolderInputs(processRef)
    set reportText to ""
    tell application "System Events"
        try
            set reportText to reportText & " frontmost=" & (name of first application process whose frontmost is true)
        end try
        try
            set focusedNode to value of attribute "AXFocusedUIElement" of processRef
            set reportText to reportText & " focused:"
            repeat with keyName in {"AXRole", "AXSubrole", "AXDescription", "AXIdentifier", "AXPlaceholderValue"}
                try
                    set reportText to reportText & (keyName as text) & "=" & (value of attribute (keyName as text) of focusedNode as text) & ";"
                end try
            end repeat
        end try
        set fieldCount to 0
        repeat with w in windows of processRef
            set windowNodes to entire contents of w
            repeat with node in windowNodes
                try
                    set nodeRole to role of node as text
                    set metadataText to ""
                    repeat with keyName in {"AXDescription", "AXIdentifier", "AXPlaceholderValue"}
                        try
                            set metadataText to metadataText & (keyName as text) & "=" & (value of attribute (keyName as text) of node as text) & ";"
                        end try
                    end repeat
                    if nodeRole contains "Text" or nodeRole contains "Combo" or metadataText contains "folder" then
                        set reportText to reportText & " [" & nodeRole & ":" & metadataText & "]"
                        set fieldCount to fieldCount + 1
                        if fieldCount >= 40 then return reportText
                    end if
                end try
            end repeat
        end repeat
    end tell
    return reportText
end describeFolderInputs

on goToFolderInput(processRef)
    tell application "System Events"
        repeat with w in windows of processRef
            set windowNodes to entire contents of w
            repeat with node in windowNodes
                try
                    set nodeRole to role of node as text
                    if nodeRole is "AXTextField" or nodeRole is "AXComboBox" then
                        set markerText to ""
                        repeat with attributeName in {"AXPlaceholderValue", "AXDescription", "AXIdentifier"}
                            try
                                set markerText to markerText & " " & (value of attribute (attributeName as text) of node as text)
                            end try
                        end repeat
                        if markerText contains "folder" or markerText contains "PathTextField" then return contents of node
                    end if
                end try
            end repeat
        end repeat
    end tell
    return missing value
end goToFolderInput

on chooseLifecyclePath(processRef, targetPath, buttonText)
    if (my waitForDialogButton(processRef, buttonText, 20)) is missing value then error "Native file panel not ready"
    tell application "System Events"
        set frontmost of processRef to true
        repeat with w in windows of processRef
            try
                if (count of sheets of w) > 0 then click sheet 1 of w
            end try
        end repeat
        keystroke "g" using {command down, shift down}
    end tell
    set folderField to missing value
    repeat 20 times
        set folderField to my goToFolderInput(processRef)
        if folderField is not missing value then exit repeat
        delay 0.2
    end repeat
    if folderField is missing value then error "Go to Folder input did not appear; control metadata:" & my describeFolderInputs(processRef)
    my nativeValue(processRef, folderField, targetPath)
    tell application "System Events" to key code 36
    repeat 20 times
        if (my goToFolderInput(processRef)) is missing value then
            set confirmButton to my findDialogButton(processRef, buttonText)
            if confirmButton is not missing value then
                if my verifyEnabled(confirmButton) then
                    tell application "System Events" to perform action "AXPress" of confirmButton
                    return
                end if
            end if
        end if
        delay 0.2
    end repeat
    error "File confirmation did not become enabled after folder navigation"
end chooseLifecyclePath

on verifyPublicClipboard(expectedValue)
    repeat 12 times
        if (the clipboard as text) is expectedValue then return
        delay 0.2
    end repeat
    error "Public clipboard value not canonical"
end verifyPublicClipboard

on lifecycleContextItem(processRef, itemName)
    repeat 12 times
        tell application "System Events"
            try
                return menu item itemName of menu 1 of processRef
            end try
            set contextNodes to entire contents of processRef
            repeat with node in contextNodes
                try
                    if role of node is "AXMenuItem" and name of node is itemName then return contents of node
                end try
            end repeat
        end tell
        delay 0.2
    end repeat
    return missing value
end lifecycleContextItem

on openProfileContext(processRef)
    my openNamedProfileContext(processRef, "Metadata Profile")
end openProfileContext

on openNamedProfileContext(processRef, profileTitle)
    set textRef to my findTextElement(processRef, profileTitle)
    if textRef is missing value then error "Profile text missing for context menu"
    tell application "System Events"
        set frontmost of processRef to true
        set candidate to contents of textRef
        repeat 10 times
            set contextRole to role of candidate as text
            set availableActions to {}
            try
                set availableActions to name of every action of candidate
            end try
            log "Profile context role: " & contextRole & "; actions: " & availableActions
            if availableActions contains "AXShowMenu" then
                perform action "AXShowMenu" of candidate
                delay 0.4
                return
            end if
            try
                set candidate to value of attribute "AXParent" of candidate
            on error
                exit repeat
            end try
        end repeat
    end tell
    error "Profile context menu has no native accessibility action"
end openNamedProfileContext

on verifyPublicMenu(processRef, expectedPresence)
    set browserMenu to my waitForElement(processRef, "roblox-browser-menu", "Open Roblox", 12)
    tell application "System Events"
        perform action "AXPress" of browserMenu
        delay 0.4
        set foundProfile to exists menu item "Open Saved Public Profile" of menu 1 of browserMenu
        key code 53
    end tell
    if foundProfile is not expectedPresence then error "Public profile browser route privacy state incorrect"
end verifyPublicMenu

on accountViewCommand(processRef, commandTitle)
    tell application "System Events"
        set frontmost of processRef to true
        set viewMenu to menu bar item "View" of menu bar 1 of processRef
        perform action "AXPress" of viewMenu
        delay 0.3
        set commandItem to menu item commandTitle of menu 1 of viewMenu
        if not (my verifyEnabled(commandItem)) then error "View command disabled: " & commandTitle
        perform action "AXPress" of commandItem
        delay 0.4
    end tell
end accountViewCommand

on accountColumnCommand(processRef, columnTitle, changeValue, expectedChecked)
    tell application "System Events"
        set frontmost of processRef to true
        set viewMenu to menu bar item "View" of menu bar 1 of processRef
        perform action "AXPress" of viewMenu
        delay 0.3
        set columnsMenu to menu item "Visible Account Columns" of menu 1 of viewMenu
        if not enabled of columnsMenu then error "Visible columns menu disabled"
        perform action "AXPress" of columnsMenu
        delay 0.3
        set columnItem to menu item columnTitle of menu 1 of columnsMenu
        if changeValue then
            if not enabled of columnItem then error "Column command disabled: " & columnTitle
            perform action "AXPress" of columnItem
            delay 0.2
            key code 36
        else
            set markText to ""
            try
                set markValue to value of attribute "AXMenuItemMarkChar" of columnItem
                if markValue is not missing value then set markText to markValue as text
            end try
            set isChecked to markText is "✓" or markText is "✔"
            if (isChecked is not expectedChecked) then error "Column preference did not persist: " & columnTitle & " mark=" & markText
            key code 53
        end if
        delay 0.4
    end tell
end accountColumnCommand

on columnTable(processRef)
    repeat 12 times
        set tableRef to my matchingElement(processRef, "profile-list", "")
        if tableRef is not missing value then
            tell application "System Events"
                if role of tableRef is "AXTable" then return tableRef
            end tell
        end if
        delay 0.3
    end repeat
    error "Account column mode did not activate"
end columnTable

on copyManagedGroup(processRef, groupName)
    set orderMenu to my waitForElement(processRef, "order-menu", "Order", 12)
    tell application "System Events"
        perform action "AXPress" of orderMenu
        delay 0.3
        set manageMenu to menu item "Manage Groups" of menu 1 of orderMenu
        perform action "AXPress" of manageMenu
        delay 0.3
        set groupMenu to menu item groupName of menu 1 of manageMenu
        perform action "AXPress" of groupMenu
        delay 0.3
        perform action "AXPress" of menu item "Copy Group Name" of menu 1 of groupMenu
    end tell
    my verifyPublicClipboard(groupName)
end copyManagedGroup

on columnAppearance(processRef, choice)
    tell application "System Events" to keystroke "," using command down
    my pressIdentifier(processRef, "settings-tab-Appearance", "Appearance", 12)
    set popupRef to my waitForElement(processRef, "appearance-picker", "", 12)
    tell application "System Events" to perform action "AXPress" of popupRef
    delay 0.3
    set choiceItem to my lifecycleContextItem(processRef, choice)
    if choiceItem is missing value then error "Appearance choice missing"
    tell application "System Events" to perform action "AXPress" of choiceItem
    delay 0.5
end columnAppearance

on logLayoutNode(processRef, node, labelText)
    if node is missing value then
        log "LAYOUT " & labelText & " MISSING"
        return
    end if
    tell application "System Events"
        set nodePosition to position of node
        set nodeSize to size of node
    end tell
    log "LAYOUT " & labelText & " x=" & (item 1 of nodePosition) & " y=" & (item 2 of nodePosition) & " w=" & (item 1 of nodeSize) & " h=" & (item 2 of nodeSize)
end logLayoutNode

on recordWorkspaceBounds(processRef, widthText)
    tell application "System Events"
        set mainWindow to window 1 of processRef
        set windowPosition to position of mainWindow
        set windowSize to size of mainWindow
    end tell
    log "LAYOUT WINDOW requested=" & widthText & " x=" & (item 1 of windowPosition) & " y=" & (item 2 of windowPosition) & " w=" & (item 1 of windowSize) & " h=" & (item 2 of windowSize)
    my logLayoutNode(processRef, my findTextElement(processRef, "Accounts"), "accounts-heading")
    my logLayoutNode(processRef, my findTextElement(processRef, "Experiences"), "experiences-heading")
    repeat with nodeID in {"profile-search", "profile-list", "add-profile-menu", "profile-edit-button", "profile-remove-button", "hide-usernames", "order-menu", "backup-menu", "profile-utilities-menu", "order-menu", "experience-search", "add-experience-button", "account-control"}
        my logLayoutNode(processRef, my matchingElement(processRef, nodeID as text, ""), nodeID as text)
    end repeat
    my logLayoutNode(processRef, my matchingElement(processRef, "open-private-invitation", "Open Private Server Link"), "private-link")
end recordWorkspaceBounds

on verifyWorkspaceBounds(processRef, requestedWidth, removeWidth, toggleHeight)
    tell application "System Events"
        set windowPosition to position of window 1 of processRef
        set windowSize to size of window 1 of processRef
    end tell
    if (item 1 of windowSize) is not requestedWidth then error "Workspace width did not settle"
    repeat with nodeID in {"profile-search", "add-profile-menu", "profile-edit-button", "profile-remove-button", "hide-usernames", "order-menu", "backup-menu", "experience-search", "add-experience-button", "account-control", "open-private-invitation", "open-preferred-experience"}
        set node to my waitForElement(processRef, nodeID as text, "", 12)
        if node is missing value then error "Layout control missing: " & nodeID
        tell application "System Events"
            set nodePosition to position of node
            set nodeSize to size of node
        end tell
        if (item 1 of nodePosition) < (item 1 of windowPosition) or ((item 1 of nodePosition) + (item 1 of nodeSize)) > ((item 1 of windowPosition) + (item 1 of windowSize)) then error "Horizontal control clipping: " & nodeID
        if (item 2 of nodePosition) < (item 2 of windowPosition) or ((item 2 of nodePosition) + (item 2 of nodeSize)) > ((item 2 of windowPosition) + (item 2 of windowSize)) then error "Vertical control clipping: " & nodeID
        if (nodeID as text) is "hide-usernames" and (item 2 of nodeSize) > (toggleHeight + 1) then error "Privacy label wrapped inside its control"
        if (nodeID as text) is "profile-remove-button" and (item 1 of nodeSize) < (removeWidth - 1) then error "Remove label truncated"
    end repeat
    repeat with headingText in {"Accounts", "Experiences"}
        set headingNode to my findTextElement(processRef, headingText as text)
        if headingNode is missing value then error "Workspace heading missing"
        tell application "System Events"
            set headingPosition to position of headingNode
            set headingSize to size of headingNode
        end tell
        if (item 1 of headingPosition) < (item 1 of windowPosition) or ((item 1 of headingPosition) + (item 1 of headingSize)) > ((item 1 of windowPosition) + (item 1 of windowSize)) then error "Heading outside workspace"
    end repeat
    log "LAYOUT VERIFIED width=" & requestedWidth & " full control bounds,privacy label and Remove label"
end verifyWorkspaceBounds

on pointerResizeWidth(processRef, targetWidth)
    tell application "System Events"
        set frontmost of processRef to true
        set windowPosition to position of window 1 of processRef
        set windowSize to size of window 1 of processRef
    end tell
    set startX to (item 1 of windowPosition) + (item 1 of windowSize) - 1
    set startY to (item 2 of windowPosition) + ((item 2 of windowSize) / 2)
    set changeX to targetWidth - (item 1 of windowSize)
    set dragScript to "ObjC.import('ApplicationServices'); if (!$.AXIsProcessTrusted()) throw Error('Pointer event permission unavailable'); var x=" & startX & ", y=" & startY & ", dx=" & changeX & "; function post(t,d){var e=$.CGEventCreateMouseEvent(null,t,$.CGPointMake(x+d,y),0);$.CGEventPost(0,e);} post(5,0);delay(0.2);post(1,0);delay(0.2);for(var i=1;i<=15;i++){post(6,dx*i/15);delay(0.08);}post(2,dx);delay(0.5);"
    do shell script "/usr/bin/osascript -l JavaScript -e " & quoted form of dragScript
end pointerResizeWidth

on verifyGroupBeforeProfile(processRef)
    set profileHeader to my waitForElement(processRef, "profile-column-header", "Profile", 12)
    set groupHeader to my waitForElement(processRef, "profile-column-group-header", "Group", 12)
    if profileHeader is missing value or groupHeader is missing value then error "Reordered column headers missing"
    tell application "System Events"
        set profilePosition to position of profileHeader
        set groupPosition to position of groupHeader
    end tell
    if (item 1 of groupPosition) >= (item 1 of profilePosition) then error "Group column did not precede Profile"
end verifyGroupBeforeProfile

on profileColumnByPosition(processRef, tableRef)
    set profileHeader to my waitForElement(processRef, "profile-column-header", "Profile", 12)
    tell application "System Events"
        set headerPosition to position of profileHeader
        repeat with columnRef in columns of tableRef
            set columnPosition to position of columnRef
            set offsetX to (item 1 of columnPosition) - (item 1 of headerPosition)
            if offsetX >= -2 and offsetX <= 2 then return contents of columnRef
        end repeat
    end tell
    error "Profile accessibility column not found at its header position"
end profileColumnByPosition

on moveGroupBeforeProfile(processRef)
    set profileHeader to my waitForElement(processRef, "profile-column-header", "Profile", 12)
    set groupHeader to my waitForElement(processRef, "profile-column-group-header", "Group", 12)
    if profileHeader is missing value or groupHeader is missing value then error "Column reorder headers missing"
    tell application "System Events"
        set profilePosition to position of profileHeader
        set groupPosition to position of groupHeader
        set groupSize to size of groupHeader
    end tell
    if (item 1 of groupPosition) <= (item 1 of profilePosition) then error "Unexpected initial Group column position"
    set startX to (item 1 of groupPosition) + ((item 1 of groupSize) / 2)
    set startY to (item 2 of groupPosition) + ((item 2 of groupSize) / 2)
    set changeX to ((item 1 of profilePosition) + 10) - startX
    set dragScript to "ObjC.import('ApplicationServices'); if (!$.AXIsProcessTrusted()) throw Error('Pointer event permission unavailable'); var x=" & startX & ", y=" & startY & ", dx=" & changeX & "; function post(t,d){var e=$.CGEventCreateMouseEvent(null,t,$.CGPointMake(x+d,y),0);$.CGEventPost(0,e);}post(5,0);delay(0.2);post(1,0);delay(0.7);for(var i=1;i<=20;i++){post(6,dx*i/20);delay(0.08);}post(2,dx);delay(0.7);"
    do shell script "/usr/bin/osascript -l JavaScript -e " & quoted form of dragScript
    my verifyGroupBeforeProfile(processRef)
    log "Native header pointer drag reordered Group before Profile."
end moveGroupBeforeProfile

on verifyRecentProfileOrder(processRef, firstTitle, secondTitle)
    repeat 20 times
        set firstNode to my findTextElement(processRef, firstTitle)
        set secondNode to my findTextElement(processRef, secondTitle)
        if firstNode is not missing value and secondNode is not missing value then
            tell application "System Events"
                set firstPosition to position of firstNode
                set secondPosition to position of secondNode
            end tell
            if (item 2 of firstPosition) < (item 2 of secondPosition) then
                log "Verified recent order: " & firstTitle & " before " & secondTitle
                return
            end if
        end if
        delay 0.3
    end repeat
    error "Recent sort did not settle: " & firstTitle & " before " & secondTitle & "; visible: " & my visibleTexts(processRef)
end verifyRecentProfileOrder

on recordColumnGeometry(processRef, tableRef)
    tell application "System Events"
        repeat with titleText in {"Profile", "Group"}
            set headerNode to my matchingElement(processRef, "column-geometry-" & titleText, titleText as text)
            if headerNode is not missing value then
                set nodePosition to position of headerNode
                set nodeSize to size of headerNode
                log "COLUMN HEADER " & titleText & " x=" & (item 1 of nodePosition) & " w=" & (item 1 of nodeSize)
            end if
        end repeat
        set ordinal to 0
        repeat with columnRef in columns of tableRef
            set ordinal to ordinal + 1
            set columnPosition to position of columnRef
            set columnSize to size of columnRef
            set headerText to "unavailable"
            try
                set associatedHeader to value of attribute "AXHeader" of columnRef
                set headerText to value of attribute "AXTitle" of associatedHeader as text
            end try
            log "COLUMN OBJECT " & ordinal & " header=" & headerText & " x=" & (item 1 of columnPosition) & " w=" & (item 1 of columnSize)
        end repeat
    end tell
end recordColumnGeometry

on changeOrderToggle(processRef, titleText)
    tell application "System Events"
        set frontmost of processRef to true
        set workspacePosition to position of window 1 of processRef
        click at {(item 1 of workspacePosition) + 25, (item 2 of workspacePosition) + 50}
        delay 0.3
    end tell
    log "Order toggle requested: " & titleText
    my pressMenuItem(processRef, "order-menu", "Order", titleText)
    tell application "System Events"
        delay 0.2
        key code 36
    end tell
    delay 0.4
end changeOrderToggle

on run argv
    set appPID to item 1 of argv as integer
    set fixturePath to item 2 of argv
    set phase to item 3 of argv
    tell application "System Events"
        set p to first application process whose unix id is appPID
        set frontmost of p to true
    end tell
    if phase is "utilities-set" then
        my createProfile(p, "guiutility_first", "Utility Profile", "Utility Team")
        my editProfile(p, "Utility Profile")
        my details(p)
        my lifecycleInput(p, "profile-description", "First")
        my saveEditor(p)
        my createProfile(p, "guiutility_other", "Excluded Profile", "Other Team")
        set editButton to my waitForElement(p, "profile-edit-button", "Edit", 12)
        if not (my selectProfileRow(p, "Utility Profile", editButton)) then error "Utility selection failed"
        repeat with appendValue in {"Second", "Third"}
            my pressMenuItem(p, "profile-utilities-menu", "Profile Utilities", "Append Description…")
            set appendNode to my waitForElement(p, "append-description-text", "", 2)
            if appendNode is missing value then
                if not (my waitUntilText(p, "Append to description?", 12)) then error "Append dialog missing"
                tell application "System Events"
                    set appendNode to value of attribute "AXFocusedUIElement" of p
                    if role of appendNode is not "AXTextField" then error "Append dialog did not focus its text field"
                end tell
            end if
            my nativeValue(p, appendNode, appendValue as text)
            my pressIdentifier(p, "confirm-append-description", "Append", 12)
            delay 0.3
        end repeat
        my editProfile(p, "Utility Profile")
        my details(p)
        set descriptionNode to my waitForElement(p, "profile-description", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of descriptionNode as text) is not "FirstSecondThird" then error "Native append inserted or replaced text"
        end tell
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        my pressMenuItem(p, "backup-menu", "Backup", "Export Selected Profile Metadata…")
        if not (my waitUntilText(p, "Export local data?", 12)) then error "Scoped export warning missing"
        tell application "System Events" to key code 36
        delay 0.6
        set selectedPath to (do shell script "/usr/bin/dirname " & quoted form of fixturePath) & "/REA Selected Metadata.json"
        my chooseLifecyclePath(p, selectedPath, "Export")
        delay 0.5
        my groupAction(p, "Utility Team", "Export Group Metadata…")
        if not (my waitUntilText(p, "Export local data?", 12)) then error "Group export warning missing"
        tell application "System Events" to key code 36
        delay 0.6
        set groupPath to (do shell script "/usr/bin/dirname " & quoted form of fixturePath) & "/REA Group Metadata.json"
        my chooseLifecyclePath(p, groupPath, "Export")
        delay 0.5
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-utilities.png")
        return "Native append concatenation and explicit selected/group metadata Save panels executed."
    end if
    if phase is "utilities-restart" or phase is "utilities-final" then
        my editProfile(p, "Utility Profile")
        my details(p)
        set descriptionNode to my waitForElement(p, "profile-description", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of descriptionNode as text) is not "FirstSecondThird" then error "Append did not persist"
        end tell
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my waitUntilText(p, "Excluded Profile", 12)) then error "Scoped export altered unrelated profile"
        return "Append and unrelated profile survived normal restart; scoped JSON validated separately."
    end if
    if phase is "behavior-set" then
        my createProfile(p, "guibehavior_v14", "Behavior Profile", "")
        my editProfile(p, "Behavior Profile")
        my details(p)
        my lifecycleInput(p, "profile-public-user-id", "1")
        my saveEditor(p)
        my pressIdentifier(p, "account-control", "Account Control", 12)
        set refreshNode to my waitForElement(p, "account-control-refresh", "", 12)
        tell application "System Events" to perform action "AXPress" of refreshNode
        delay 0.3
        set intervalNode to my lifecycleContextItem(p, "Every 30 seconds")
        if intervalNode is missing value then error "Observation interval choice missing"
        tell application "System Events" to perform action "AXPress" of intervalNode
        my pressIdentifier(p, "account-control-status", "", 12)
        my pressIdentifier(p, "account-control-done", "Done", 12)
        my pressIdentifier(p, "hide-usernames", "Hide Usernames", 12)
        my columnAppearance(p, "Dark")
        my pressIdentifier(p, "reset-appearance", "Reset Appearance", 12)
        set appearanceNode to my waitForElement(p, "appearance-picker", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of appearanceNode as text) is not "System" then error "Appearance-only reset did not restore System"
        end tell
        my pressIdentifier(p, "settings-tab-General", "General", 12)
        set privacyNode to my waitForElement(p, "settings-hide-usernames", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of privacyNode as integer) is not 1 then error "Appearance-only reset changed privacy"
        end tell
        my pressIdentifier(p, "settings-hide-usernames", "", 12)
        my pressIdentifier(p, "settings-tab-Diagnostics", "Diagnostics", 12)
        my pressIdentifier(p, "settings-developer-diagnostics", "", 12)
        my pressIdentifier(p, "settings-verbose-diagnostics", "", 12)
        tell application "System Events" to keystroke "w" using command down
        my editProfile(p, "Behavior Profile")
        my lifecycleInput(p, "entry-second-field", "Behavior Profile")
        my saveEditor(p)
        tell application "System Events" to keystroke "," using command down
        my pressIdentifier(p, "settings-tab-Diagnostics", "Diagnostics", 12)
        if not (my waitUntilText(p, "Local metadata saved", 12)) then error "Opt-in fixed event log did not record successful edit"
        my pressIdentifier(p, "clear-event-log", "Clear Event Log", 12)
        if not (my waitUntilAbsent(p, "Local metadata saved", 12)) then error "Event log did not clear"
        my pressIdentifier(p, "settings-tab-Behavior", "Behavior", 12)
        repeat with toggleID in {"settings-disable-images", "settings-local-age", "settings-shuffle-least", "settings-notifications"}
            set toggleNode to my waitForElement(p, toggleID as text, "", 12)
            if toggleNode is missing value then error "Behavior toggle missing: " & toggleID
            tell application "System Events"
                if (value of attribute "AXValue" of toggleNode as integer) is not 0 then error "Behavior opt-in enabled by default"
            end tell
        end repeat
        if (my waitForElement(p, "settings-launch-login", "", 12)) is missing value then error "Launch login control missing"
        repeat with toggleID in {"settings-disable-images", "settings-local-age", "settings-shuffle-least"}
            my pressIdentifier(p, toggleID as text, "", 12)
        end repeat
        set popupNode to my waitForElement(p, "settings-region", "", 12)
        tell application "System Events" to perform action "AXPress" of popupNode
        delay 0.3
        set choiceNode to my lifecycleContextItem(p, "United Kingdom")
        if choiceNode is missing value then error "Region choice missing"
        tell application "System Events" to perform action "AXPress" of choiceNode
        delay 0.6
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-behavior-set.png")
        tell application "System Events" to keystroke "w" using command down
        set loadNode to my waitForElement(p, "load-public-avatar", "", 12)
        if loadNode is missing value then error "Profile avatar control missing"
        if my verifyEnabled(loadNode) then error "Global image disable did not disable request"
        my editProfile(p, "Behavior Profile")
        my details(p)
        if not (my waitUntilText(p, "0 days", 12)) then error "Local inactivity did not use local creation"
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        return "Behavior opt-ins default off; region, image disable and local inactivity set. No login registration, permission request, image network or Player operation."
    end if
    if phase is "behavior-restart" then
        tell application "System Events" to keystroke "," using command down
        my pressIdentifier(p, "settings-tab-Behavior", "Behavior", 12)
        repeat with toggleID in {"settings-disable-images", "settings-local-age", "settings-shuffle-least"}
            set toggleNode to my waitForElement(p, toggleID as text, "", 12)
            tell application "System Events"
                if (value of attribute "AXValue" of toggleNode as integer) is not 1 then error "Behavior preference did not persist"
            end tell
        end repeat
        if not (my waitUntilText(p, "United Kingdom", 12)) then error "Date region did not persist"
        my pressIdentifier(p, "settings-tab-General", "General", 12)
        my pressIdentifier(p, "settings-reset-preferences", "Reset Preferences", 12)
        my pressIdentifier(p, "confirm-reset-preferences", "Reset Preferences", 12)
        delay 0.5
        my pressIdentifier(p, "settings-tab-Behavior", "Behavior", 12)
        repeat with toggleID in {"settings-disable-images", "settings-local-age", "settings-shuffle-least", "settings-notifications"}
            set toggleNode to my waitForElement(p, toggleID as text, "", 12)
            tell application "System Events"
                if (value of attribute "AXValue" of toggleNode as integer) is not 0 then error "Behavior reset did not restore opt-in off"
            end tell
        end repeat
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-behavior-reset.png")
        tell application "System Events" to keystroke "w" using command down
        set loadNode to my waitForElement(p, "load-public-avatar", "", 12)
        if not (my verifyEnabled(loadNode)) then error "Reset did not restore explicit avatar control"
        if (my matchingElement(p, "public-avatar-image", "")) is not missing value then error "Reset automatically loaded avatar"
        return "Behavior region/opt-ins persisted; confirmed reset restored defaults without loading images."
    end if
    if phase is "behavior-final" then
        if not (my waitUntilText(p, "Behavior Profile", 12)) then error "Preferences reset lost profile"
        tell application "System Events" to keystroke "," using command down
        my pressIdentifier(p, "settings-tab-Behavior", "Behavior", 12)
        repeat with toggleID in {"settings-disable-images", "settings-local-age", "settings-shuffle-least", "settings-notifications"}
            set toggleNode to my waitForElement(p, toggleID as text, "", 12)
            tell application "System Events"
                if (value of attribute "AXValue" of toggleNode as integer) is not 0 then error "Reset did not persist"
            end tell
        end repeat
        my pressIdentifier(p, "settings-tab-Diagnostics", "Diagnostics", 12)
        repeat with toggleID in {"settings-developer-diagnostics", "settings-verbose-diagnostics"}
            set toggleNode to my waitForElement(p, toggleID as text, "", 12)
            tell application "System Events"
                if (value of attribute "AXValue" of toggleNode as integer) is not 0 then error "Diagnostics opt-in reset did not persist"
            end tell
        end repeat
        tell application "System Events" to keystroke "w" using command down
        my pressIdentifier(p, "account-control", "Account Control", 12)
        if not (my waitUntilText(p, "Every 10 seconds", 12)) then error "Global reset did not restore observation interval"
        set statusNode to my waitForElement(p, "account-control-status", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of statusNode as integer) is not 0 then error "Global reset did not restore observation status flag"
        end tell
        my pressIdentifier(p, "account-control-done", "Done", 12)
        return "Reset persisted through second normal restart. OS permission/login approval and actual notifications NOT RUN."
    end if
    if phase is "recent-set" then
        my createProfile(p, "guirecentalpha", "Recent Alpha", "")
        my createProfile(p, "guirecentzulu", "Recent Zulu", "")
        my editProfile(p, "Recent Zulu")
        my details(p)
        my lifecycleInput(p, "profile-preferred-place", "1818")
        my saveEditor(p)
        my verifyRecentProfileOrder(p, "Recent Alpha", "Recent Zulu")
        my pressIdentifier(p, "open-preferred-experience", "Open Preferred", 12)
        if not (my waitUntilText(p, "Experience link handed to your browser.", 30)) then error "Official browser handoff was not accepted"
        tell application "System Events" to set frontmost of p to true
        my changeOrderToggle(p, "Sort by Last Browser Handoff")
        delay 0.4
        my verifyRecentProfileOrder(p, "Recent Zulu", "Recent Alpha")
        my changeOrderToggle(p, "Manual Profile Order")
        delay 0.4
        my verifyRecentProfileOrder(p, "Recent Alpha", "Recent Zulu")
        set orderNode to my waitForElement(p, "order-menu", "Order", 12)
        tell application "System Events" to perform action "AXPress" of orderNode
        delay 0.3
        set sortNode to my lifecycleContextItem(p, "Sort by Last Browser Handoff")
        if sortNode is missing value then error "Recent sort menu action missing"
        tell application "System Events"
            if enabled of sortNode then error "Recent sorting remained actionable in manual mode"
            key code 53
        end tell
        my changeOrderToggle(p, "Manual Profile Order")
        delay 0.4
        my verifyRecentProfileOrder(p, "Recent Zulu", "Recent Alpha")
        return "Last-browser-handoff ordering and manual-mode precedence passed. Browser URL acceptance only,no login or Player observation."
    end if
    if phase is "recent-restart" then
        my verifyRecentProfileOrder(p, "Recent Zulu", "Recent Alpha")
        my accountViewCommand(p, "Account Columns")
        set tableRef to my columnTable(p)
        my verifyRecentProfileOrder(p, "Recent Zulu", "Recent Alpha")
        my changeOrderToggle(p, "Sort by Last Browser Handoff")
        delay 0.4
        my verifyRecentProfileOrder(p, "Recent Alpha", "Recent Zulu")
        return "Recent ordering persisted through restart and native table; disabling restores alphabetical order."
    end if
    if phase is "recent-final" then
        set tableRef to my columnTable(p)
        my verifyRecentProfileOrder(p, "Recent Alpha", "Recent Zulu")
        my accountViewCommand(p, "Account Columns")
        my verifyRecentProfileOrder(p, "Recent Alpha", "Recent Zulu")
        return "Disabled recent sorting and native table mode persisted; List restored."
    end if
    if phase is "metadata-set" then
        my createProfile(p, "guimetadatav12", "Metadata Profile", "")
        my editProfile(p, "Metadata Profile")
        my details(p)
        my pressIdentifier(p, "add-custom-field", "Add Custom Field", 12)
        my nativeValue(p, my lifecycleField(p, "custom-field-value-", 1), "Builder")
        my pressIdentifier(p, "entry-save-button", "Save", 12)
        if (my waitForElement(p, "editor-error", "", 12)) is missing value then error "Empty field name accepted"
        my nativeValue(p, my lifecycleField(p, "custom-field-name-", 1), "Password")
        my pressIdentifier(p, "entry-save-button", "Save", 12)
        if not (my waitUntilText(p, "Keep sign-in details", 12)) then error "Credential-named field accepted"
        my nativeValue(p, my lifecycleField(p, "custom-field-name-", 1), "Role")
        my lifecycleInput(p, "profile-preferred-place", "not-a-place")
        my pressIdentifier(p, "entry-save-button", "Save", 12)
        if not (my waitUntilText(p, "Enter a numeric place ID", 12)) then error "Invalid preferred place accepted"
        my lifecycleInput(p, "profile-preferred-place", "00012345")
        my lifecycleInput(p, "profile-public-user-id", "https://evil.test/users/123/profile")
        my pressIdentifier(p, "entry-save-button", "Save", 12)
        if not (my waitUntilText(p, "Enter a positive Roblox user ID", 12)) then error "Invalid public profile accepted"
        my lifecycleInput(p, "profile-public-user-id", "https://www.roblox.com/users/00123/profile")
        my lifecycleInput(p, "profile-preferred-job", "not-a-job")
        my pressIdentifier(p, "entry-save-button", "Save", 12)
        if not (my waitUntilText(p, "Enter a public Job ID", 12)) then error "Invalid public Job ID accepted"
        my lifecycleInput(p, "profile-preferred-job", "01234567-89AB-CDEF-0123-456789ABCDEF")
        my saveEditor(p)
        my editProfile(p, "Metadata Profile")
        my details(p)
        my verifyField(p, "Role", "Builder")
        my lifecycleInput(p, "profile-preferred-place", "99")
        my pressIdentifier(p, "entry-save-button", "Save", 12)
        if not (my waitUntilText(p, "Clear or change the saved public Job ID", 12)) then error "Place change silently retained stale Job ID"
        my lifecycleInput(p, "profile-preferred-place", "00012345")
        my nativeValue(p, my lifecycleField(p, "custom-field-name-", 1), "Team")
        my nativeValue(p, my lifecycleField(p, "custom-field-value-", 1), "Blue")
        my pressIdentifier(p, "add-custom-field", "Add Custom Field", 12)
        my nativeValue(p, my lifecycleField(p, "custom-field-name-", 2), "team")
        my nativeValue(p, my lifecycleField(p, "custom-field-value-", 2), "Duplicate")
        my pressIdentifier(p, "entry-save-button", "Save", 12)
        if (my waitForElement(p, "editor-error", "", 12)) is missing value then error "Duplicate field name accepted"
        set removeButton to my lifecycleField(p, "remove-custom-field-", 2)
        tell application "System Events" to perform action "AXPress" of removeButton
        my saveEditor(p)
        return "Custom fields added, edited; empty, duplicate and credential names rejected."
    end if
    if phase is "metadata-restart" then
        my editProfile(p, "Metadata Profile")
        my details(p)
        my verifyField(p, "Team", "Blue")
        set publicIDField to my waitForElement(p, "profile-public-user-id", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of publicIDField as text) is not "123" then error "Public profile ID changed across restart or recovery"
        end tell
        set preferredField to my waitForElement(p, "profile-preferred-place", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of preferredField as text) is not "12345" then error "Preferred place changed across restart or backup recovery"
        end tell
        set jobField to my waitForElement(p, "profile-preferred-job", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of jobField as text) is not "01234567-89ab-cdef-0123-456789abcdef" then error "Public Job ID changed across restart or backup recovery"
        end tell
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Editor remained open"
        set backupPath to (do shell script "/usr/bin/dirname " & quoted form of fixturePath) & "/REA Metadata Backup.json"
        my pressMenuItem(p, "backup-menu", "Backup", "Export Organizer Backup")
        if not (my waitUntilText(p, "Export local data?", 12)) then error "Export confirmation missing"
        tell application "System Events" to key code 36
        delay 0.6
        my chooseLifecyclePath(p, backupPath, "Export")
        delay 0.5
        my pressIdentifier(p, "profile-remove-button", "Remove", 12)
        my pressIdentifier(p, "confirm-remove-profiles", "Remove Profiles", 12)
        if not (my waitUntilAbsent(p, "Metadata Profile", 12)) then error "Profile was not removed"
        my pressMenuItem(p, "backup-menu", "Backup", "Import Organizer Backup")
        my chooseLifecyclePath(p, backupPath, "Open")
        if not (my waitUntilText(p, "Metadata Profile", 12)) then error "Metadata backup did not restore profile"
        my editProfile(p, "Metadata Profile")
        my details(p)
        my verifyField(p, "Team", "Blue")
        set publicIDField to my waitForElement(p, "profile-public-user-id", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of publicIDField as text) is not "123" then error "Public profile ID changed across restart or recovery"
        end tell
        set preferredField to my waitForElement(p, "profile-preferred-place", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of preferredField as text) is not "12345" then error "Preferred place changed across restart or backup recovery"
        end tell
        set jobField to my waitForElement(p, "profile-preferred-job", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of jobField as text) is not "01234567-89ab-cdef-0123-456789abcdef" then error "Public Job ID changed across restart or backup recovery"
        end tell
        set removeButton to my lifecycleField(p, "remove-custom-field-", 1)
        tell application "System Events" to perform action "AXPress" of removeButton
        my saveEditor(p)
        return "Custom fields survived restart and native backup recovery; removal saved."
    end if
    if phase is "metadata-final" then
        my editProfile(p, "Metadata Profile")
        my details(p)
        set remainingFields to 0
        tell application "System Events"
            repeat with w in windows of p
                set windowNodes to entire contents of w
            repeat with node in windowNodes
                    try
                        if (value of attribute "AXIdentifier" of node as text) starts with "custom-field-name-" then set remainingFields to remainingFields + 1
                    end try
                end repeat
            end repeat
        end tell
        if remainingFields > 0 then error "Removed field returned after restart"
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Editor remained open"
        if (my waitForElement(p, "load-public-avatar", "", 12)) is missing value then error "Optional public avatar control missing"
        my openProfileContext(p)
        set copyIDItem to my lifecycleContextItem(p, "Copy Public User ID")
        if copyIDItem is missing value then error "Public ID copy action missing"
        tell application "System Events" to perform action "AXPress" of copyIDItem
        my verifyPublicClipboard("123")
        my openProfileContext(p)
        set copyURLItem to my lifecycleContextItem(p, "Copy Public Profile URL")
        if copyURLItem is missing value then error "Public URL copy action missing"
        tell application "System Events" to perform action "AXPress" of copyURLItem
        my verifyPublicClipboard("https://www.roblox.com/users/123/profile")
        my openProfileContext(p)
        set jobCopyItem to my lifecycleContextItem(p, "Copy Saved Public Job ID")
        if jobCopyItem is missing value then error "Saved public Job ID copy missing"
        tell application "System Events" to perform action "AXPress" of jobCopyItem
        my verifyPublicClipboard("01234567-89ab-cdef-0123-456789abcdef")
        my verifyPublicMenu(p, true)
        my pressIdentifier(p, "hide-usernames", "Hide Usernames", 12)
        if not (my identifierAbsent(p, "load-public-avatar", 12)) then error "Public avatar control exposed while masked"
        my openProfileContext(p)
        set editItem to my lifecycleContextItem(p, "Edit Profile")
        if editItem is missing value then error "Masked profile context menu did not open"
        tell application "System Events"
            set activeMenu to value of attribute "AXParent" of editItem
            if role of activeMenu is not "AXMenu" then error "Unexpected profile menu parent"
            set contextChildren to value of attribute "AXChildren" of activeMenu
            set contextNames to {}
            repeat with node in contextChildren
                try
                    set end of contextNames to name of node as text
                end try
            end repeat
        end tell
        if contextNames contains "Copy Public User ID" or contextNames contains "Copy Public Profile URL" or contextNames contains "Copy Username" or contextNames contains "Copy Saved Public Job ID" then error "Masked identity copy action exposed"
        tell application "System Events" to key code 53
        my verifyPublicMenu(p, false)
        my editProfile(p, "Metadata Profile")
        my details(p)
        set maskedField to my waitForElement(p, "profile-public-user-id", "", 12)
        tell application "System Events"
            if (value of attribute "AXSubrole" of maskedField as text) is not "AXSecureTextField" then error "Public ID editor not masked"
        end tell
        set maskedJob to my waitForElement(p, "profile-preferred-job", "", 12)
        tell application "System Events"
            if (value of attribute "AXSubrole" of maskedJob as text) is not "AXSecureTextField" then error "Saved public Job ID editor not masked"
        end tell
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Masked editor remained open"
        my pressIdentifier(p, "hide-usernames", "Hide Usernames", 12)
        my editProfile(p, "Metadata Profile")
        my details(p)
        my lifecycleInput(p, "profile-preferred-job", "")
        my saveEditor(p)
        my editProfile(p, "Metadata Profile")
        my details(p)
        set clearedJob to my waitForElement(p, "profile-preferred-job", "", 12)
        set retainedPlace to my waitForElement(p, "profile-preferred-place", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of clearedJob as text) is not "" then error "Public Job ID did not clear"
            if (value of attribute "AXValue" of retainedPlace as text) is not "12345" then error "Clearing Job ID removed preferred place"
        end tell
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Cleared Job ID editor remained open"
        return "Custom metadata, public ID and Job ID validation/normalization/restart/backup/copy/masking/explicit-clear verified; no server join or sign-in proof."
    end if
    if phase is "groups-set" then
        my createGroup(p, "Empty Group")
        my createGroup(p, "Source Group")
        my createProfile(p, "guigroupv12", "Group Member", "Source Group")
        my pressIdentifier(p, "group-header-Source Group", "", 12)
        my lifecycleInput(p, "entry-first-field", "Renamed Group")
        my saveEditor(p)
        my editProfile(p, "Group Member")
        my lifecycleInput(p, "entry-group-field", "Empty Group")
        my saveEditor(p)
        my groupAction(p, "Empty Group", "Collapse Group")
        if not (my waitUntilAbsent(p, "Group Member", 12)) then error "Group did not collapse"
        return "Empty and occupied groups created, renamed, profile moved and collapsed."
    end if
    if phase is "groups-restart" then
        if not (my waitUntilText(p, "Group collapsed", 12)) then error "Collapse state did not persist"
        if not (my waitUntilAbsent(p, "Group Member", 12)) then error "Collapsed member visible"
        if (my waitForElement(p, "group-header-Renamed Group", "", 12)) is missing value then error "Group rename did not persist"
        my groupAction(p, "Empty Group", "Expand Group")
        if not (my waitUntilText(p, "Group Member", 12)) then error "Group did not expand"
        my groupAction(p, "Empty Group", "Remove Group")
        if not (my waitUntilText(p, "Remove group and keep its profiles?", 12)) then error "Group removal confirmation missing"
        tell application "System Events" to key code 53
        if (my waitForElement(p, "group-header-Empty Group", "", 12)) is missing value then error "Canceled removal deleted group"
        my groupAction(p, "Empty Group", "Remove Group")
        my pressIdentifier(p, "confirm-remove-group", "Remove Group", 12)
        if not (my identifierAbsent(p, "group-header-Empty Group", 12)) then error "Confirmed group removal failed"
        if not (my waitUntilText(p, "Group Member", 12)) then error "Removing group removed member"
        my editProfile(p, "Group Member")
        set groupField to my waitForElement(p, "entry-group-field", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of groupField as text) is not "" then error "Removed group remains on profile"
        end tell
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        return "Collapse/rename persisted; expand, cancel and confirmed group deletion preserved member."
    end if
    if phase is "groups-final" then
        if not (my identifierAbsent(p, "group-header-Empty Group", 12)) then error "Removed group returned"
        if not (my waitUntilText(p, "Group Member", 12)) then error "Ungrouped member missing after restart"
        return "Group deletion and member preservation survived restart."
    end if
    if phase is "selection-set" then
        my createProfile(p, "guiselectfirst", "Selected Profile", "")
        my createProfile(p, "guiselectother", "Other Profile", "")
        my editProfile(p, "Selected Profile")
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Editor remained open"
        return "Selected local profile saved."
    end if
    if phase is "selection-restart" then
        set editButton to my waitForElement(p, "profile-edit-button", "Edit", 12)
        if not (my verifyEnabled(editButton)) then error "Selection was not restored after restart"
        my pressIdentifier(p, "profile-edit-button", "Edit", 12)
        set nameField to my waitForElement(p, "entry-first-field", "", 12)
        tell application "System Events"
            if (value of attribute "AXValue" of nameField as text) is not "guiselectfirst" then error "Wrong profile selection restored"
        end tell
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Editor remained open"
        my lifecycleInput(p, "profile-search", "Other Profile")
        if not (my waitUntilAbsent(p, "Selected Profile", 12)) then error "Search did not hide selected profile"
        delay 0.5
        if my verifyEnabled(editButton) then error "Filtered selection remained actionable"
        my lifecycleInput(p, "profile-search", "")
        if not (my waitUntilText(p, "Selected Profile", 12)) then error "Clearing search lost profile"
        if my verifyEnabled(editButton) then error "Clearing search resurrected hidden selection"
        my editProfile(p, "Selected Profile")
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Editor remained open"
        my pressIdentifier(p, "profile-remove-button", "Remove", 12)
        my pressIdentifier(p, "confirm-remove-profiles", "Remove Profiles", 12)
        if not (my waitUntilAbsent(p, "Selected Profile", 12)) then error "Selected profile deletion failed"
        return "Selection restored exact local profile; filter and deletion cleared it safely."
    end if
    if phase is "selection-final" then
        if not (my waitUntilText(p, "Other Profile", 12)) then error "Unrelated profile missing"
        set editButton to my waitForElement(p, "profile-edit-button", "Edit", 12)
        if my verifyEnabled(editButton) then error "Deleted selection returned after restart"
        return "Deleted selection stayed cleared after restart."
    end if
    if phase is "diagnostics-set" then
        my createProfile(p, "guilayout_v13", "Layout Profile", "")
        my editProfile(p, "Layout Profile")
        my details(p)
        my lifecycleInput(p, "profile-preferred-place", "12345")
        my saveEditor(p)
        if (my waitForElement(p, "open-preferred-experience", "", 12)) is missing value then error "Preferred action missing for layout fixture"
        tell application "System Events"
            set size of window 1 of p to {850, 530}
        end tell
        delay 1
        set removeNode to my waitForElement(p, "profile-remove-button", "", 12)
        set toggleNode to my waitForElement(p, "hide-usernames", "", 12)
        tell application "System Events"
            set removeBaseline to size of removeNode
            set toggleBaseline to size of toggleNode
        end tell
        tell application "System Events"
            set size of window 1 of p to {700, 480}
            delay 0.5
            set actualSize to size of window 1 of p
            if item 1 of actualSize > 710 or item 2 of actualSize > 490 then error "Native window did not resize"
        end tell
        if (my waitForElement(p, "profile-list", "", 12)) is missing value then error "Profile list lost after resize"
        if (my waitForElement(p, "add-experience-button", "Add Experience", 12)) is missing value then error "Experience controls lost after resize"
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-resized.png")
        delay 1.5
        my recordWorkspaceBounds(p, "700 settled")
        my verifyWorkspaceBounds(p, 700, item 1 of removeBaseline, item 2 of toggleBaseline)
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-resized-settled.png")
        tell application "System Events" to set size of window 1 of p to {650, 480}
        delay 1.5
        my recordWorkspaceBounds(p, "650 settled")
        my verifyWorkspaceBounds(p, 650, item 1 of removeBaseline, item 2 of toggleBaseline)
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-resized-minimum.png")
        tell application "System Events" to set size of window 1 of p to {650, 420}
        delay 1.5
        my recordWorkspaceBounds(p, "650x420 minimum")
        my verifyWorkspaceBounds(p, 650, item 1 of removeBaseline, item 2 of toggleBaseline)
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-minimum-height.png")
        tell application "System Events" to set size of window 1 of p to {850, 480}
        delay 0.5
        my pointerResizeWidth(p, 700)
        my recordWorkspaceBounds(p, "700 pointer drag")
        my verifyWorkspaceBounds(p, 700, item 1 of removeBaseline, item 2 of toggleBaseline)
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-resized-pointer.png")


        tell application "System Events"
            set size of window 1 of p to {850, 530}
            keystroke "," using command down
        end tell
        my pressIdentifier(p, "settings-tab-Diagnostics", "Diagnostics", 12)
        if not (my waitUntilText(p, "ARM64", 12)) then error "ARM64 diagnostic architecture missing"
        my pressIdentifier(p, "export-diagnostics", "Export Diagnostics", 12)
        set reportPath to (do shell script "/usr/bin/dirname " & quoted form of fixturePath) & "/REA Diagnostics.json"
        my chooseLifecyclePath(p, reportPath, "Save")
        set reportExists to false
        repeat 20 times
            try
                do shell script "/bin/test -f " & quoted form of reportPath
                set reportExists to true
                exit repeat
            end try
            delay 0.2
        end repeat
        if not reportExists then error "Diagnostic file was not created after Save"
        my pressIdentifier(p, "check-public-api", "", 12)
        set observedStatus to ""
        repeat 40 times
            if my waitUntilText(p, "Public server request succeeded.", 1) then
                set observedStatus to "Public server request succeeded."
                exit repeat
            end if
            if my waitUntilText(p, "Public server request failed or is unavailable.", 1) then
                set observedStatus to "Public server request failed or is unavailable."
                exit repeat
            end if
            delay 0.2
        end repeat
        if observedStatus is "" then error "Explicit public API status never completed"
        log "Native explicit API result: " & observedStatus
        return "Native narrow window retained both panels; diagnostic JSON exported through Save panel."
    end if
    if phase is "window-quit" then
        tell application "System Events"
            set frontmost of p to true
            keystroke "q" using command down
        end tell
        return "Normal app quit requested."
    end if
    if phase is "window-set" then
        tell application "System Events"
            set size of window 1 of p to {700, 480}
            delay 1
            set savedSize to size of window 1 of p
            if (item 1 of savedSize) is not 700 or (item 2 of savedSize) is not 480 then error "Window did not accept saved size"
        end tell
        return "Native window resized to700x480 for restart check."
    end if
    if phase is "window-restart" or phase is "window-final" then
        if (my waitForElement(p, "profile-list", "", 12)) is missing value then error "Restarted organizer missing"
        tell application "System Events" to set restoredSize to size of window 1 of p
        if (item 1 of restoredSize) is not 700 or (item 2 of restoredSize) is not 480 then error "Native window size not restored: " & (item 1 of restoredSize) & "x" & (item 2 of restoredSize)
        return "Native window size survived restart."
    end if

    if phase is "avatar-ui-set" then
        my createProfile(p, "guiavatar_alpha", "Avatar Alpha", "")
        my editProfile(p, "Avatar Alpha")
        my details(p)
        my lifecycleInput(p, "profile-public-user-id", "1")
        my saveEditor(p)
        my createProfile(p, "guiavatar_beta", "Avatar Beta", "")
        my editProfile(p, "Avatar Beta")
        my details(p)
        my lifecycleInput(p, "profile-public-user-id", "1")
        my saveEditor(p)
        set editButton to my waitForElement(p, "profile-edit-button", "Edit", 12)
        if not (my selectProfileRow(p, "Avatar Alpha", editButton)) then error "First avatar owner selection failed"
        my pressIdentifier(p, "load-public-avatar", "Load Public Avatar", 12)
        if not (my waitUntilText(p, "Public image; account ownership and sign-in are unverified.", 70)) then error "Public avatar provider did not produce a decoded preview"
        if (my waitForElement(p, "public-avatar-image", "Public avatar for the entered profile ID", 12)) is missing value then error "Decoded avatar image missing"
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-avatar-loaded.png")
        if not (my selectProfileRow(p, "Avatar Beta", editButton)) then error "Second same-ID avatar owner selection failed"
        set loadButton to my waitForElement(p, "load-public-avatar", "Load Public Avatar", 12)
        if not (my verifyEnabled(loadButton)) then error "New local owner retained old loaded preview"
        if (my matchingElement(p, "public-avatar-image", "Public avatar for the entered profile ID")) is not missing value then error "Same-ID owner switch retained previous image"
        my pressIdentifier(p, "load-public-avatar", "Load Public Avatar", 12)
        if not (my waitUntilText(p, "Public image; account ownership and sign-in are unverified.", 70)) then error "Second explicit public preview unavailable"
        my pressIdentifier(p, "hide-usernames", "Hide Usernames", 12)
        if not (my identifierAbsent(p, "load-public-avatar", 12)) then error "Masked avatar request control exposed"
        if (my matchingElement(p, "public-avatar-image", "Public avatar for the entered profile ID")) is not missing value then error "Masked loaded avatar exposed"
        my pressIdentifier(p, "hide-usernames", "Hide Usernames", 12)
        set loadButton to my waitForElement(p, "load-public-avatar", "Load Public Avatar", 12)
        if not (my verifyEnabled(loadButton)) then error "Unmask retained hidden preview state"
        if (my matchingElement(p, "public-avatar-image", "Public avatar for the entered profile ID")) is not missing value then error "Unmask resurrected previous image"
        return "Explicit live public preview, same-ID local owner reset and loaded-image masking passed; no deterministic in-flight cancellation claim."
    end if
    if phase is "avatar-ui-restart" or phase is "avatar-ui-final" then
        set loadButton to my waitForElement(p, "load-public-avatar", "Load Public Avatar", 12)
        if loadButton is missing value then error "Avatar owner selection/public metadata did not restore"
        if not (my verifyEnabled(loadButton)) then error "Restart retained loaded/loading avatar state"
        if (my matchingElement(p, "public-avatar-image", "Public avatar for the entered profile ID")) is not missing value then error "Avatar image persisted across restart"
        return "Public metadata/selection restored without automatic image loading."
    end if

    if phase is "columns-set" then
        my createProfile(p, "guicolumn_first", "Columns Alpha", "Column Team")
        my createProfile(p, "guicolumn_second", "Columns Beta", "")
        my editProfile(p, "Columns Alpha")
        my details(p)
        my lifecycleInput(p, "profile-description", "Column Details")
        my lifecycleInput(p, "profile-public-user-id", "123")
        my lifecycleInput(p, "profile-preferred-place", "12345")
        my lifecycleInput(p, "profile-preferred-job", "01234567-89AB-CDEF-0123-456789ABCDEF")
        my saveEditor(p)
        my accountViewCommand(p, "Account Columns")
        set tableRef to my columnTable(p)
        if not (my waitUntilText(p, "Columns Alpha", 12)) then error "Column profile missing"
        if not (my waitUntilText(p, "Columns Beta", 12)) then error "Second column profile missing"
        my accountColumnCommand(p, "Username", true, false)
        my accountColumnCommand(p, "Description", true, true)
        if not (my waitUntilText(p, "Column Details", 12)) then error "Description column missing"
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-columns-visible.png")
        my editProfile(p, "Columns Alpha")
        my lifecycleInput(p, "entry-second-field", "Columns Edited")
        my saveEditor(p)
        if not (my waitUntilText(p, "Columns Edited", 12)) then error "Column edit did not refresh"
        my openNamedProfileContext(p, "Columns Edited")
        set columnJobCopy to my lifecycleContextItem(p, "Copy Saved Public Job ID")
        if columnJobCopy is missing value then error "Native column Job ID copy action missing"
        tell application "System Events" to perform action "AXPress" of columnJobCopy
        my verifyPublicClipboard("01234567-89ab-cdef-0123-456789abcdef")
        my accountColumnCommand(p, "Username", true, true)
        my accountColumnCommand(p, "Public User ID", true, true)
        if not (my waitUntilText(p, "guicolumn_first", 12)) then error "Visible username column missing"
        my pressIdentifier(p, "hide-usernames", "Hide Usernames", 12)
        if not (my waitUntilAbsent(p, "guicolumn_first", 12)) then error "Masked column username exposed"
        if not (my waitUntilAbsent(p, "guicolumn_second", 12)) then error "Second masked username exposed"
        if not (my waitUntilAbsent(p, "Column Details", 12)) then error "Masked description exposed"
        if not (my waitUntilAbsent(p, "123", 12)) then error "Masked public identity exposed"
        my openNamedProfileContext(p, "Columns Edited")
        if (my lifecycleContextItem(p, "Edit Profile")) is missing value then error "Masked native column context menu did not open"
        if (my lifecycleContextItem(p, "Copy Saved Public Job ID")) is not missing value then error "Masked native column Job ID copy exposed"
        tell application "System Events" to key code 53
        my lifecycleInput(p, "profile-search", "Columns Beta")
        if not (my waitUntilAbsent(p, "Columns Edited", 12)) then error "Column search did not filter"
        set editButton to my waitForElement(p, "profile-edit-button", "Edit", 12)
        if my verifyEnabled(editButton) then error "Hidden column selection remained actionable"
        my lifecycleInput(p, "profile-search", "")
        if not (my waitUntilText(p, "Columns Edited", 12)) then error "Column search clearing lost profile"
        if my verifyEnabled(editButton) then error "Column filter resurrected selection"
        tell application "System Events"
            set frontmost of p to true
            keystroke "f" using command down
            delay 0.3
            key code 36
            delay 0.4
            key code 125
            delay 0.5
            keystroke "e" using command down
        end tell
        set aliasField to my waitForElement(p, "entry-second-field", "", 12)
        if aliasField is missing value then error "Native table keyboard edit unavailable"
        tell application "System Events"
            if (value of attribute "AXValue" of aliasField as text) is not "Columns Beta" then error "Native keyboard selected wrong row"
        end tell
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Column keyboard editor remained open"
        my pressIdentifier(p, "hide-usernames", "Hide Usernames", 12)
        my accountColumnCommand(p, "Username", true, false)
        my copyManagedGroup(p, "Column Team")
        set headerRef to my waitForElement(p, "profile-column-header", "Profile", 12)
        if headerRef is missing value then error "Native Profile column header unavailable"
        tell application "System Events"
            set headerPosition to position of headerRef
            set headerSize to size of headerRef
            set firstColumn to column 1 of tableRef
            set columnSize to size of firstColumn
            set beforeWidth to item 1 of columnSize
        end tell
        set startX to (item 1 of headerPosition) + (item 1 of headerSize) - 1
        set startY to (item 2 of headerPosition) + ((item 2 of headerSize) / 2)
        set dragScript to "ObjC.import('ApplicationServices'); if (!$.AXIsProcessTrusted()) throw Error('Pointer event permission unavailable'); var x=" & startX & ", y=" & startY & "; function post(t,dx){var e=$.CGEventCreateMouseEvent(null,t,$.CGPointMake(x+dx,y),0);$.CGEventPost(0,e);} post(5,0);delay(0.2);post(1,0);delay(0.2);for(var d=5;d<=30;d+=5){post(6,d);delay(0.08);}post(2,30);delay(0.4);"
        do shell script "/usr/bin/osascript -l JavaScript -e " & quoted form of dragScript
        delay 0.7
        tell application "System Events"
            set resizedColumnSize to size of firstColumn
            set actualWidth to item 1 of resizedColumnSize
        end tell
        if actualWidth < (beforeWidth + 28) or actualWidth > (beforeWidth + 32) then error "Native header drag did not resize column: " & beforeWidth & " -> " & actualWidth
        log "Native header pointer drag resized Profile column: " & beforeWidth & " -> " & actualWidth
        set widthNote to actualWidth as text
        set widthPath to (do shell script "/usr/bin/dirname " & quoted form of fixturePath) & "/rea-column-width.txt"
        do shell script "/usr/bin/printf %s " & quoted form of widthNote & " > " & quoted form of widthPath
        return "Native columns create/select/edit/filter, privacy, keyboard and group copy passed."
    end if
    if phase is "columns-restart" then
        set tableRef to my columnTable(p)
        if not (my waitUntilText(p, "Columns Edited", 12)) then error "Column edit did not survive restart"
        my accountColumnCommand(p, "Username", false, false)
        my accountColumnCommand(p, "Description", false, true)
        my accountColumnCommand(p, "Public User ID", false, true)
        set widthPath to (do shell script "/usr/bin/dirname " & quoted form of fixturePath) & "/rea-column-width.txt"
        set expectedWidth to do shell script "/bin/cat " & quoted form of widthPath
        if expectedWidth is not "NOT_RUN" then
            my recordColumnGeometry(p, tableRef)
            set restoredProfile to my profileColumnByPosition(p, tableRef)
            tell application "System Events" to set restoredColumn to size of restoredProfile
            if (item 1 of restoredColumn) is not (expectedWidth as integer) then error "Native column width did not persist: expected=" & expectedWidth & " actual=" & (item 1 of restoredColumn)
        end if
        my moveGroupBeforeProfile(p)
        my recordColumnGeometry(p, tableRef)
        set movedProfile to my profileColumnByPosition(p, tableRef)
        tell application "System Events" to set movedSize to size of movedProfile
        set movedWidth to item 1 of movedSize as text
        do shell script "/usr/bin/printf %s " & quoted form of movedWidth & " > " & quoted form of widthPath
        log "Post-reorder Profile AX width baseline: " & movedWidth
        my accountViewCommand(p, "Account Columns")
        if (my waitForElement(p, "group-header-Column Team", "", 12)) is missing value then error "List group workflow missing after columns"
        return "Column visibility and mode persisted; List View and group headers restored."
    end if
    if phase is "columns-final" then
        if (my waitForElement(p, "group-header-Column Team", "", 12)) is missing value then error "List mode did not survive restart"
        my accountViewCommand(p, "Account Columns")
        set tableRef to my columnTable(p)
        my verifyGroupBeforeProfile(p)
        set widthPath to (do shell script "/usr/bin/dirname " & quoted form of fixturePath) & "/rea-column-width.txt"
        set expectedWidth to do shell script "/bin/cat " & quoted form of widthPath
        my recordColumnGeometry(p, tableRef)
        set finalProfile to my profileColumnByPosition(p, tableRef)
        tell application "System Events" to set finalSize to size of finalProfile
        if (item 1 of finalSize) is not (expectedWidth as integer) then error "Post-reorder width did not persist: " & expectedWidth & " -> " & (item 1 of finalSize)
        log "Native column order and post-reorder exact width survived restarts and List/Table transitions."
        my accountColumnCommand(p, "Username", false, false)
        my accountColumnCommand(p, "Description", false, true)
        my editProfile(p, "Columns Edited")
        my pressIdentifier(p, "entry-cancel-button", "Cancel", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Column palette target editor remained open"
        my columnAppearance(p, "Light")
        my pressIdentifier(p, "theme-import", "Import Theme…", 12)
        set themePath to (do shell script "/usr/bin/dirname " & quoted form of fixturePath) & "/rea-column-theme.json"
        my chooseLifecyclePath(p, themePath, "Open")
        if not (my waitUntilText(p, "Column Theme", 12)) then error "Column theme import failed"
        tell application "System Events" to keystroke "w" using command down
        delay 0.5
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-columns-theme-light.png")
        my columnAppearance(p, "Dark")
        tell application "System Events" to keystroke "w" using command down
        delay 0.5
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-columns-theme-dark.png")
        return "Column preferences survived both modes/restarts; Light/Dark palette screenshots captured."
    end if
    error "Unknown lifecycle phase"
end run
