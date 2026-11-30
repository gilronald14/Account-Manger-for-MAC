on matchingElement(processRef, identifier, labelText)
    tell application "System Events"
        repeat with windowRef in windows of processRef
            set elements to entire contents of windowRef
            repeat with elementRef in elements
                try
                    if value of attribute "AXIdentifier" of elementRef is identifier then return contents of elementRef
                end try
                try
                    if value of attribute "AXTitle" of elementRef is labelText then return contents of elementRef
                end try
                try
                    if value of attribute "AXDescription" of elementRef is labelText then return contents of elementRef
                end try
            end repeat
        end repeat
    end tell
    return missing value
end matchingElement

on run argv
    set appPID to item 1 of argv as integer
    tell application "System Events" to set testProcess to first application process whose unix id is appPID
    set accountControl to my matchingElement(testProcess, "account-control", "Account Control")
    if accountControl is missing value then error "Account Control accessibility element was unavailable"
    tell application "System Events" to perform action "AXPress" of accountControl

    repeat 15 times
        set doneButton to my matchingElement(testProcess, "account-control-done", "Done")
        if doneButton is not missing value then
            tell application "System Events" to perform action "AXPress" of doneButton
            return "Hosted GUI interaction opened and dismissed Account Control."
        end if
        delay 0.2
    end repeat
    error "Account Control did not expose a dismiss button"
end run
