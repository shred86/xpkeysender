local socket = require("socket")

-- IP address of the virtual machine
local listener_ip = "192.168.64.2"

local listener_port = 27900

-- Key that will be sent to virtual machine
local key1_name = "n"
local key2_name = "m"
local key3_name = "k"

-- Global TCP client socket variable
local client = nil

-- Function to create and connect the socket once
local function connect()
    if client ~= nil then
        return true -- already connected
    end

    client = socket.tcp()
    client:settimeout(0)  -- non-blocking

    local success, err = client:connect(listener_ip, listener_port)
    if not success and err ~= "timeout" then
        logMsg("Failed to connect to VM: " .. tostring(err))
        client = nil
        return false
    end
    logMsg("Connected to VM at " .. listener_ip .. ":" .. listener_port)
    return true
end

-- Function to send command over the persistent socket
local function send_command(command)
    if client == nil then
        local ok = connect()
        if not ok then
            logMsg("Cannot send command, not connected")
            return
        end
    end

    local send_ok, send_err = client:send(command .. "\n")
    if not send_ok then
        logMsg("Failed to send data: " .. tostring(send_err))
        client:close()
        client = nil
        return
    end

    -- Try to read response (non-blocking)
    local response, recv_err = client:receive("*l")
    if response then
        logMsg("VM Response: " .. response)
    elseif recv_err ~= "timeout" then
        logMsg("Receive error: " .. tostring(recv_err))
        client:close()
        client = nil
    end
end

-- Key press/release functions
function send_key_press(key_name)
    send_command("hold_" .. key_name)
end

function send_key_release(key_name)
    send_command("release_" .. key_name)
end

-- Create command to trigger on key press/release in X-Plane
create_command(
    "FlyWithLua/xpkeysender/send_key1",
    "Send key press 1 to VM",
    "send_key_press('" .. key1_name .. "')",   -- on key press
    "",                                       -- do nothing while holding the key in X-Plane
    "send_key_release('" .. key1_name .. "')"  -- on key release
)

create_command(
    "FlyWithLua/xpkeysender/send_key2",
    "Send key press 2 to VM",
    "send_key_press('" .. key2_name .. "')",   -- on key press
    "",                                       -- do nothing while holding the key in X-Plane
    "send_key_release('" .. key2_name .. "')"  -- on key release
)

create_command(
    "FlyWithLua/xpkeysender/send_key3",
    "Send key press 3 to VM",
    "send_key_press('" .. key3_name .. "')",   -- on key press
    "",                                       -- do nothing while holding the key in X-Plane
    "send_key_release('" .. key3_name .. "')"  -- on key release
)

-- Try reconnecting every 5 seconds if disconnected
local last_connect_attempt = 0
do_every_frame("try_reconnect()")

function try_reconnect()
    if client == nil then
        local t = os.clock()
        if t - last_connect_attempt > 5 then
            connect()
            last_connect_attempt = t
        end
    end
end