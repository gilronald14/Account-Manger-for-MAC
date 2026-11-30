on namedButton(windowRef, wanted)
    tell application "System Events"
        set elements to entire contents of windowRef
        repeat with elementRef in elements
            try
                if role of elementRef is "AXButton" then
                    if name of elementRef is wanted or description of elementRef is wanted then return contents of elementRef
                end if
            end try
        end repeat
    end tell
    return missing value
end namedButton

on run argv
    set appPID to item 1 of argv as integer
    tell application "System Events"
        set testProcess to first application process whose unix id is appPID
        set mainWindow to first window of testProcess
    end tell
    set accountControl to my namedButton(mainWindow, "Account Control")
    if accountControl is missing value then error "Account Control button was not accessible"
    tell application "System Events" to click accountControl

    repeat 15 times
        tell application "System Events" to set activeWindow to first window of testProcess
        set doneButton to my namedButton(activeWindow, "Done")
        if doneButton is not missing value then
            tell application "System Events" to click doneButton
            return "Hosted GUI interaction opened and dismissed Account Control."
        end if
        delay 0.2
    end repeat
    error "Account Control did not expose a dismiss button"
end run
