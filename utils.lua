local utils = {
    internet = {},
    time = {}
}


function utils.internet.get_safe(url, headers, binary)
    local response, err, err_message = http.get(url, headers, binary)
    if response then
        local resp = response.readAll()
        response.close()
        return true, resp
    else
        return false, {err, err_message}
    end
end

function utils.internet.print_error(err_bundle)
    error("Error: " .. err_bundle[1] .. " - " .. err_bundle[2].readAll())
end

function utils.internet.url_encode(str)
    if str == nil then
        return ""
    end

    str = string.gsub(str, "\n", "\r\n")
    str = string.gsub(str, "([^%w%-_%.~])", function(char)
        return string.format("%%%02X", string.byte(char))
    end)
    return str
end

function utils.time.format_time(time, max_time)
    if max_time == nil then
        max_time = time
    end
    local hours = math.floor(time / 3600)
    local minutes = math.floor((time % 3600) / 60)
    local seconds = math.floor(time % 60)

    if max_time >= 3600 then
        return string.format("%d:%02d:%02d", hours, minutes, seconds)
    elseif max_time >= 60 then
        return string.format("%d:%02d", minutes, seconds)
    else
        return string.format("%d", seconds)
    end
    return 'ERR'
end

return utils