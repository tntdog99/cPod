local utils = require('utils')
-- check for updates


-- get installed version
local version_file = fs.open(".version", "r")
local installed_version = version_file.readAll()
version_file.close()


-- check the github repo for the latest version

local success, latest_version = utils.internet.get_safe("https://raw.githubusercontent.com/tntdog99/cPod/refs/heads/main/.version.lua")

if success then
    if installed_version ~= latest_version then
        print("a new version of cPod is available! Installed: " .. installed_version .. ", Latest: " .. latest_version)
        print("Would you like to update? (y/n)")
        local choice = read()
        if choice == "y" then
            shell.run("wget run https://raw.githubusercontent.com/tntdog99/cPod/refs/heads/main/install.lua")
            sleep(3)
            os.reboot()
        end
    end
else
    utils.internet.print_error(latest_version)
end

-- get things ready for main program

term.clear()
term.setCursorBlink(false)
term.setCursorPos(1, 1)

shell.run('main.lua')