-- Uses the shared workspace accessibility helpers. Reads only public server metadata.
on serverRows(processRef)
    set resultRows to {}
    set seenIDs to {}
    tell application "System Events"
        repeat with w in windows of processRef
            set nodes to entire contents of w
            repeat with node in nodes
                set marker to ""
                try
                    set marker to value of attribute "AXIdentifier" of node as text
                end try
                if marker starts with "public-server-population-" and marker is not in seenIDs then
                    set end of seenIDs to marker
                    set labelText to value of attribute "AXValue" of node as text
                    set population to word 1 of labelText as integer
                    set serverMaximumCount to word 3 of labelText as integer
                    set jobID to text 26 thru -1 of marker
                    set end of resultRows to {population, serverMaximumCount, jobID}
                end if
            end repeat
        end repeat
    end tell
    return resultRows
end serverRows

on waitServerPage(processRef)
    delay 0.5
    repeat 80 times
        set refreshNode to my matchingElement(processRef, "public-server-refresh", "")
        if refreshNode is not missing value then
            tell application "System Events"
                if enabled of refreshNode then
                    set pageRows to my serverRows(processRef)
                    if (count of pageRows) is 0 then error "Live public page has no rows: " & my visibleTexts(processRef)
                    return pageRows
                end if
            end tell
        end if
        delay 0.3
    end repeat
    error "Live public server request did not finish within the bounded wait"
end waitServerPage

on verifyServerSort(pageRows, ascendingOrder)
    set previousCount to missing value
    repeat with rowData in pageRows
        set currentCount to item 1 of rowData
        if previousCount is not missing value then
            if ascendingOrder and currentCount < previousCount then error "Fewest First order incorrect"
            if not ascendingOrder and currentCount > previousCount then error "Most First order incorrect"
        end if
        set previousCount to currentCount
    end repeat
end verifyServerSort

on chooseServerSort(processRef, titleText)
    set choiceNode to my waitForElement(processRef, "public-server-sort-choice-" & titleText, titleText, 12)
    if choiceNode is missing value then error "Server sort choice unavailable: " & titleText
    tell application "System Events"
        log "Server sort native role: " & (role of choiceNode as text)
        perform action "AXPress" of choiceNode
    end tell
    delay 0.4
end chooseServerSort

on checkCopyDisabled(processRef)
    set copyNode to my waitForElement(processRef, "public-server-copy", "", 12)
    if copyNode is missing value then error "Public Job ID copy control missing"
    tell application "System Events"
        if enabled of copyNode then error "Stale server selection remained copyable"
    end tell
end checkCopyDisabled

on verifyServerCopy(processRef, pageRows, leastOnly)
    my pressIdentifier(processRef, "public-server-copy", "Copy Job ID", 12)
    if not (my waitUntilText(processRef, "Job ID copied.", 12)) then error "Job ID copy feedback missing"
    set copiedID to the clipboard as text
    set matchedCount to missing value
    set minimumCount to item 1 of item 1 of pageRows
    repeat with rowData in pageRows
        if (item 1 of rowData) < minimumCount then set minimumCount to item 1 of rowData
        ignoring case
            if (item 3 of rowData as text) is copiedID then set matchedCount to item 1 of rowData
        end ignoring
    end repeat
    if matchedCount is missing value then error "Copied Job ID is outside the displayed page"
    if leastOnly and matchedCount is not minimumCount then error "Least-populated selection did not choose a minimum"
end verifyServerCopy

on run argv
    set appPID to item 1 of argv as integer
    tell application "System Events"
        set p to first application process whose unix id is appPID
        set frontmost of p to true
    end tell
    repeat with placeReference in {"1818", "4924922222"}
        set placeIDText to placeReference as text
        my pressIdentifier(p, "add-experience-button", "Add Experience", 12)
        my setFieldValue(p, "entry-first-field", placeIDText, 12)
        my setFieldValue(p, "entry-second-field", "Public Server Probe " & placeIDText, 12)
        my pressIdentifier(p, "entry-save-button", "Save", 12)
        if not (my identifierAbsent(p, "entry-save-button", 12)) then error "Server probe favorite editor remained open"
        my pressMenuItem(p, ("experience-actions-" & placeIDText), "Experience Actions", "Browse Public Servers")
        set pageRows to my waitServerPage(p)
        set distinctPopulations to {}
        repeat with rowData in pageRows
            if (item 1 of rowData) is not in distinctPopulations then set end of distinctPopulations to item 1 of rowData
        end repeat
        log "Live page " & placeIDText & " rows=" & (count of pageRows) & " distinct populations=" & (count of distinctPopulations)
        my checkCopyDisabled(p)
        my verifyServerSort(pageRows, true)
        my chooseServerSort(p, "Most First")
        set pageRows to my serverRows(p)
        my verifyServerSort(pageRows, false)
        my pressIdentifier(p, "public-server-least", "Select Least Populated", 12)
        my verifyServerCopy(p, pageRows, true)
        my pressIdentifier(p, "public-server-shuffle", "Shuffle Selection", 12)
        my verifyServerCopy(p, pageRows, false)
        my pressIdentifier(p, "public-server-hide-full", "Hide full", 12)
        delay 0.4
        repeat with rowData in (my serverRows(p))
            if (item 1 of rowData) >= (item 2 of rowData) then error "Hide full retained a full server"
        end repeat
        my pressIdentifier(p, "public-server-hide-full", "Hide full", 12)
        my chooseServerSort(p, "Fewest First")
        my pressIdentifier(p, "public-server-refresh", "Refresh", 12)
        set pageRows to my waitServerPage(p)
        my checkCopyDisabled(p)
        my verifyServerSort(pageRows, true)
        set nextNode to my waitForElement(p, "public-server-next", "", 12)
        tell application "System Events" to set hasNext to enabled of nextNode
        if hasNext then
            my pressIdentifier(p, "public-server-next", "Next", 12)
            set pageRows to my waitServerPage(p)
            my checkCopyDisabled(p)
            my verifyServerSort(pageRows, true)
            set previousNode to my waitForElement(p, "public-server-previous", "", 12)
            tell application "System Events"
                if not enabled of previousNode then error "Provider next page has no previous action"
            end tell
            my pressIdentifier(p, "public-server-previous", "Previous", 12)
            set pageRows to my waitServerPage(p)
            my checkCopyDisabled(p)
            log "Live provider next/previous pages exercised."
        else
            log "Live provider pagination: NOT RUN (no next cursor on this response)."
        end if
        do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/lifecycle-public-servers-" & placeIDText & ".png")
        my pressIdentifier(p, "public-server-done", "Done", 12)
        if not (my identifierAbsent(p, "public-server-list", 12)) then error "Server browser did not dismiss"
        if (my waitForElement(p, "add-experience-button", "", 12)) is missing value then error "Organizer missing after server browser"
    end repeat
    return "Live public server GUI sorting/filtering/selection/copy/refresh passed; pagination reported separately. No authentication,browser handoff or Player join executed."
end run
