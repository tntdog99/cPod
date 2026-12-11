-- downloads cPod onto a device



-- deps: aukit, basalt, taskmaster


-- taskmaster
if not fs.exists('taskmaster.lua') then
    shell.run('wget https://gist.githubusercontent.com/MCJack123/1678fb2c240052f1480b07e9053d4537/raw/f46633323577bc6a206c8d17dc9edf857b9f7e6b/taskmaster.lua')
end

-- aukit

if not fs.exists('aukit.lua') then
    shell.run('wget https://github.com/tntdog99/AUKit/releases/download/v1.10.0/aukit.min.lua')
    fs.move('aukit.min.lua', 'aukit.lua')
end

-- basalt

if not fs.exists('basalt.lua') then
    shell.run("wget run https://basalt.madefor.cc/2.5/install.lua minified")
end


-- get main program

local files = { "main.lua", "startup.lua", "utils.lua", ".version" }
local base_url = "https://raw.githubusercontent.com/tntdog99/cPod/refs/heads/main/"

for _, file in ipairs(files) do
    if fs.exists(file) then
        fs.delete(file)
    end
    shell.run("wget", base_url .. file)
end


print('Done!')