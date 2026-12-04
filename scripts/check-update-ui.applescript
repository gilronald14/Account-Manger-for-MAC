on run argv
    set appPID to item 1 of argv as integer
    set p to missing value
    repeat 40 times
        tell application "System Events"
            try
                set p to first application process whose unix id is appPID
            end try
        end tell
        if p is not missing value then exit repeat
        delay 0.25
    end repeat
    if p is missing value then error "Packaged process did not register"
    tell application "System Events" to set frontmost of p to true
    if (my waitForElement(p, "add-profile-menu", "Add Profile", 30)) is missing value then error "Packaged workspace unavailable"
    tell application "System Events" to keystroke "," using command down
    my pressIdentifier(p, "settings-tab-General", "General", 20)
    set checkButton to my waitForElement(p, "check-for-updates", "Check for Updates", 20)
    if checkButton is missing value then error "Update check button missing"
    if not (my verifyEnabled(checkButton)) then error "Update check unexpectedly started automatically"
    if (my matchingElement(p, "update-check-status", "")) is not missing value then error "Fresh Settings already contains an update result"
    if (my waitForElement(p, "browse-rea-builds", "Browse REA Builds", 12)) is missing value then error "Development builds navigation missing"
    tell application "System Events" to perform action "AXPress" of checkButton
    set statusNode to my waitForElement(p, "update-check-status", "", 70)
    if statusNode is missing value then error "Bounded update check did not complete"
    tell application "System Events" to set statusText to value of attribute "AXValue" of statusNode as text
    set isAvailable to statusText starts with "A newer published REA release is available:"
    set isRateLimited to statusText is "GitHub is limiting update checks. Wait before trying again."
    if statusText is not "No published stable REA release is available." and not (statusText starts with "No newer stable release found.") and not isAvailable and not isRateLimited then error "Live release check unavailable: " & statusText
    set releaseLink to my matchingElement(p, "view-published-release", "")
    if isAvailable and releaseLink is missing value then error "Newer release lacks review link"
    if not isAvailable and releaseLink is not missing value then error "Unavailable or older release offered a review link"
    set downloadButton to my matchingElement(p, "download-published-release", "")
    if isAvailable and downloadButton is missing value then error "Newer release lacks download availability control"
    if not isAvailable and downloadButton is not missing value then error "Unavailable or older release offered a download"
    if isRateLimited then log "Live stable-release availability and binary transfer: NOT RUN (provider rate limited); exact accessible rate-limit message and absence of release/download actions verified."
    set becameEnabled to false
    repeat 20 times
        if my verifyEnabled(checkButton) then
            set becameEnabled to true
            exit repeat
        end if
        delay 0.2
    end repeat
    if not becameEnabled then error "Update button did not recover after completion"
    do shell script "/usr/sbin/screencapture -x " & quoted form of ((do shell script "/usr/bin/printenv RUNNER_TEMP") & "/update-check-general.png")
    tell application "System Events"
        keystroke "w" using command down
        delay 0.4
        keystroke "," using command down
    end tell
    my pressIdentifier(p, "settings-tab-General", "General", 20)
    set reopenedButton to my waitForElement(p, "check-for-updates", "Check for Updates", 20)
    if reopenedButton is missing value or not (my verifyEnabled(reopenedButton)) then error "Reopened Settings unavailable or started another check"
    return "Packaged live update GUI passed: " & statusText & " Accessible status and action availability checked; browser handoff and package verification are separate."
end run
