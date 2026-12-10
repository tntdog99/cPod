local basalt = require('basalt')
local taskmaster = require('taskmaster')
local aukit = require('aukit')


local frame = basalt.getMainFrame()

local TERMINAL_WIDTH, TERMINAL_HEIGHT = term.getSize()


-- get main stuff set up
local main_tabs = frame:addTabControl({
    width = TERMINAL_WIDTH,
    height = TERMINAL_HEIGHT
})




-- TODO, create settings menu, WIP
-- TODO, make player menu.


-- displayed settings that can be changed in the menu

-- note, this does not store the setting, its the template for each setting that can be changed, settings are saved with the settings api
local SETTINGS_LIST = {
    {
        display_name = 'cPod server url',
        description = "The url of the server used to download files",
        internal_name = 'cPod.server_url',
        type = 'string',
        default = 'https://turtleserver.org/audio-player/'
    }
}


for _, setting in pairs(SETTINGS_LIST) do
    settings.define(
        setting.internal_name,
        {
            description = setting.description,
            default = setting.default,
            type = setting.type
        }
    )
end

local settings_tab = main_tabs:addTab("Settings")

local settings_sub_tabs = settings_tab:addTabControl({
    width = TERMINAL_WIDTH,
    height = TERMINAL_HEIGHT
})

-- add all the settings to the settings tab

for _, setting in pairs(SETTINGS_LIST) do
    local setting_tab = settings_sub_tabs:addTab(setting.display_name)

    local setting_value = settings.get(setting.internal_name)

    local setting_label = setting_tab:addLabel({
        text = "Current value: " .. tostring(setting_value),
        width = TERMINAL_WIDTH,
        height = 1,
        x = 1,
        y = 1
    })

    local setting_type = setting_tab:addLabel({
        text = "Type: " .. setting.type,
        width = TERMINAL_WIDTH,
        height = 1,
        x = 1,
        y = 2
    })

    local setting_input = setting_tab:addInput({
        width = TERMINAL_WIDTH - 2,
        height = 1,
        x = 1,
        y = 3,
        placeholder = "Enter new value"
    })

    local setting_button = setting_tab:addButton({
        text = "Save",
        width = 10,
        height = 1,
        x = 1,
        y = 5
    })

    setting_button:onClick(function ()
        local new_value = setting_input:getText()
        settings.set(setting.internal_name, new_value)
        setting_label:setText("Current value: " .. tostring(new_value))
    end)
    
        
end




local player_tab = main_tabs:addTab("Player")

basalt.run()