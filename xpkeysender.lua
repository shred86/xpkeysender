-- FlywithLua script for mapping a key in X-Plane to be sent over the network (e.g., to a virtual machine)
local socket = require("socket")

-- IP address of the virtual/remote machine
local listener_ip = "192.168.64.2"

local listener_port = 27900

-- Key that will be sent
local key_name = "n"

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

function send_key_press()
    send_command("hold_" .. key_name)
end

function send_key_release()
    send_command("release_" .. key_name)
end

-- Create command to trigger on key press/release in X-Plane
create_command(
    "FlyWithLua/xpkeysender/send_key",
    "Send key press to VM",
    "send_key_press()",   -- on key press
    "",                   -- do nothing while holding the key in X-Plane
    "send_key_release()"  -- on key release
)

-- Optional: try reconnecting every 5 seconds if disconnected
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
