local basalt = require('basalt')
local taskmaster = require('taskmaster')
local aukit = require('aukit')
local utils = require('utils')

local frame = basalt.getMainFrame()

local TERMINAL_WIDTH, TERMINAL_HEIGHT = term.getSize()

local player_state = basalt.state('url_input')

local player_video_state = {
    song_name = nil,
    next_up = nil, -- holds the next up song urls
    current_song = nil 

}




local MARGIN = 2




-- TODO, make player menu.
    -- TODO line 147
    -- TODO line 158

-- TODO add more customization options to the settings menu

-- displayed settings that can be changed in the menu

-- note, this does not store the setting, its the template for each setting that can be changed, settings are saved with the settings api
local SETTINGS_LIST = {
    {
        display_name = 'Server url',
        description = "The url of the server used to download files",
        internal_name = 'cPod.server_url',
        type = 'string', -- used for the selection screen
        setting_type = 'string', -- what it uses for settings.define
        default = 'https://turtleserver.org/audio-player/'
    },
    {
        display_name = 'Main tab color primary',
        description = "The color of the main tab when active",
        internal_name = 'cPod.main_tab_color_primary',
        type = 'color',
        setting_type = 'string',
        default = 'blue'
    },
    {
        display_name = 'Main tab color secondary',
        description = "The color of the main tab when not active",
        internal_name = 'cPod.main_tab_color_secondary',
        type = 'color',
        setting_type = 'string',
        default = 'black'
    },
    {
        display_name = 'Main background color',
        description = "The color of the background for the entire program",
        internal_name = 'cPod.main_background_color',
        type = 'color',
        setting_type = 'string',
        default = 'black'
    }
}


for _, setting in pairs(SETTINGS_LIST) do
    settings.define(
        setting.internal_name,
        {
            description = setting.description,
            default = setting.default,
            type = setting.setting_type
        }
    )
end


local MAIN_TAB_COLOR_PRIMARY = colors[settings.get('cPod.main_tab_color_primary')]
local MAIN_TAB_COLOR_SECONDARY = colors[settings.get('cPod.main_tab_color_secondary')]
local MAIN_BACKGROUND_COLOR = colors[settings.get('cPod.main_background_color')]

local SERVER_URL = settings.get('cPod.server_url')

local up_next_column
local current_time_label
local song_time_label
local song_name_label

local function get_playlist_info(playlist_url)
    local request_url = SERVER_URL .. 'read_videos?video_url=' .. utils.internet.url_encode(playlist_url)

    local worked, response = utils.internet.get_safe(request_url)
    if worked == false then
        utils.internet.print_error(response)
        return nil
    end
    return textutils.unserializeJSON(response)
end


local function clear_object(object)
    local objects = object:getChildren()
    for _, child in ipairs(objects) do
        object:removeChild(child)
    end
end

local function change_video(new_url)
    
    local next_up = get_playlist_info(new_url)

    player_video_state.current_song = next_up[1]

    -- remove the first video from the list, as that is the current one that should be playings
    player_video_state.next_up = {table.unpack(next_up, 2)}

    clear_object(up_next_column)
    if player_video_state.next_up ~= nil then
        for _, video in ipairs(player_video_state.next_up) do
            local display = video.title
            local list_row = up_next_column:addRow({
            height = 3,
            width = basalt.fill()
            })
            local play_next_button = list_row:addButton({
                text = '>',
                height = basalt.fill(),
                width = 3
            })
            list_row:addLabel({
                background = colours.lightGrey,
                text = ' ',
                width = 1,
                height = basalt.fill(),
            })
            local next_label = list_row:addLabel({
                text = display,
                background = colors.gray,
                height = basalt.fill(),
                width = basalt.fill()
            })

        end
    end
    local song_duration = player_video_state.current_song.duration
    current_time_label:setText(utils.time.format_time(0, song_duration))
    song_time_label:setText(utils.time.format_time(song_duration, song_duration))
    song_name_label:setText(player_video_state.current_song.title)
end




-- get main stuff set up
local main_tabs = frame:addTabControl({
    width = TERMINAL_WIDTH,
    height = TERMINAL_HEIGHT,
    activeBackground = MAIN_TAB_COLOR_PRIMARY,
    background = MAIN_TAB_COLOR_SECONDARY,
    headerBackground = MAIN_TAB_COLOR_SECONDARY,
    
})




local player_tab = main_tabs:addTab("Player")

local settings_tab = main_tabs:addTab("Settings")

local settings_tab_state = basalt.state(1)

local settings_dropdown = settings_tab:addDropdown({
    text = "Select setting",
    width = TERMINAL_WIDTH,
    dropHeight = 5,
    dropBackground = colors.gray,
    background = colors.gray,
    y = 2
})


-- add all the settings to the settings tab

for tab_index, setting in pairs(SETTINGS_LIST) do
    settings_dropdown:addItem({
        text = setting.display_name,
        value = tab_index
    })
    local setting_tab = settings_tab:addFrame({
        height = TERMINAL_HEIGHT - 1,
        width = TERMINAL_WIDTH,
        visible = basalt.computed(function() return settings_tab_state:get() == tab_index end),
        y = 3,
        background = MAIN_BACKGROUND_COLOR
    })

    
    local setting_value = settings.get(setting.internal_name)

    local label_column = setting_tab:addColumn({
        gap = 1,
        background = MAIN_BACKGROUND_COLOR,

    })

    local setting_label = label_column:addLabel({
        text = "Current value: " .. tostring(setting_value),
        width = TERMINAL_WIDTH - MARGIN,
        background = false
    })

    local setting_description = label_column:addLabel({
        text = "Description: " .. setting.description,
        width = TERMINAL_WIDTH - MARGIN,
        background = false
    })

    local setting_type = label_column:addLabel({
        text = "Type: " .. setting.type,
        width = TERMINAL_WIDTH - MARGIN,
        background = false
    })
    local setting_input
    if setting.type == 'string' then
        setting_input = label_column:addInput({
            width = TERMINAL_WIDTH - MARGIN,
            placeholder = "Enter new value",
            foreground = colors.white
        })
    elseif setting.type == 'color' then
        setting_input = label_column:addDropdown({
            width = TERMINAL_WIDTH - MARGIN,
            text = "Select color",
            dropHeight = 5,
        })
        for color_index, color in pairs(colors) do
            if type(color) == 'number' then
                setting_input:addItem({
                    text = color_index,
                    value = color_index
                })
            end
        end
    end
    local button_column = setting_tab:addColumn({
        gap = 1,
        y = basalt.computed(function() return label_column.y + label_column.height + 1 end),
        background = MAIN_BACKGROUND_COLOR
    })


    local setting_button = button_column:addButton({
        text = "Save",
        width = 10,
        height = 1,
        alignSelf = "center",
        background = colors.gray,
    })

    local setting_reset_button = button_column:addButton({
        text = "Reset to default",
        width = 20,
        height = 1,
        background = colors.red,
        alignSelf = "center",
    })

    setting_button:onClick(function ()
        local new_value
        if setting.type == 'string' then
            new_value = setting_input:getText()
        elseif setting.type == 'color' then
            local selected_item = setting_input:getSelectedItem()
            if selected_item == nil then
                return
            end
            new_value = selected_item.value
        end
        settings.set(setting.internal_name, new_value)
        settings.save()
        setting_label:setText("Current value: " .. tostring(new_value))
    end)
    
    setting_reset_button:onClick(function ()
        settings.set(setting.internal_name, setting.default)
        settings.save()
        setting_label:setText("Current value: " .. tostring(setting.default))
        
    end)
        
end


settings_dropdown:onSelect(function(self, index)
    settings_tab_state:set(index)
end)

local url_input_frame = player_tab:addFrame({
    visible = basalt.computed(function() return player_state:get() == "url_input" end),
    height = TERMINAL_HEIGHT - 1,
    width = TERMINAL_WIDTH,
    background = MAIN_BACKGROUND_COLOR
})

local song_frame = player_tab:addFrame({
    visible = basalt.computed(function() return player_state:get() == "playing" end),
    height = TERMINAL_HEIGHT - 1,
    width = TERMINAL_WIDTH - MARGIN,
    x = MARGIN,
    background = MAIN_BACKGROUND_COLOR
})


url_input_frame:addLabel({
    text = 'Enter Youtube URL:',
    width = TERMINAL_WIDTH - MARGIN,
    y = 2,
    background = MAIN_BACKGROUND_COLOR
})
local url_input_element = url_input_frame:addInput({
    placeholder = 'Enter URL',
    width = TERMINAL_WIDTH - MARGIN,
    y = 3,
})

local url_input_button = url_input_frame:addButton({
    text = 'Play',
    width = 10,
    height = 1,
    y = 4,
})

url_input_button:onClick(function ()
    local url = url_input_element:getText()
    if url == "" then
        return
    end

    -- TODO, validate the url is a valid youtube url

    -- TODO, download the audio from the youtube url and play it

    change_video(url)

    player_state:set("playing")
end)


song_name_label = song_frame:addLabel({
    text = 'song_name',
    y = 2,
    background = false,
})

local progress_bar = song_frame:addProgressBar({
    y = 4,
    width = song_frame.width,
})

local time_progress_row = song_frame:addRow({
    y = 5,
    width = song_frame.width,
    justify = 'spaceBetween'
})

current_time_label = time_progress_row:addLabel({
    text = 'current_time',
    background = false,
})
song_time_label = time_progress_row:addLabel({
    text = 'song_time',
    background = false,
})

local playback_button_row = song_frame:addRow({
    y = 6,
    justify = 'spaceBetween'
})


local seek_left_button = playback_button_row:addButton({
    text = '<<',
    width = 2,
    height = 1,
    background = MAIN_BACKGROUND_COLOR,
})

local pause_button = playback_button_row:addButton({
    text = ' \16',
    width = 3,
    height = 1,
    background = MAIN_BACKGROUND_COLOR
})

local seek_right_button = playback_button_row:addButton({
    text = '>>',
    width = 2,
    height = 1,
    background = MAIN_BACKGROUND_COLOR,
})



up_next_column = song_frame:addColumn({
    y = 8,
    width = song_frame.width,
    alignSelf = "center",
})


basalt.run()