local utils = {
    internet = {}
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

return utils