-- downloads cPod onto a device

-- deps: aukit, basalt, taskmaster


-- taskmaster

shell.run('wget https://gist.githubusercontent.com/MCJack123/1678fb2c240052f1480b07e9053d4537/raw/f46633323577bc6a206c8d17dc9edf857b9f7e6b/taskmaster.lua')

-- aukit

shell.run('wget https://github.com/MCJack123/AUKit/releases/download/1.9.1/aukit.min.lua')

-- basalt

shell.run("wget run https://basalt.madefor.cc/2.5/install.lua minified")