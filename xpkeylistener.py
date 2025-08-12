import socket
import threading
from pynput.keyboard import Controller

HOST = '0.0.0.0'   # Listen on all interfaces
PORT = 27900       # Same port as sender

keyboard = Controller()
held_keys = set()
lock = threading.Lock()

def handle_command(cmd):
    cmd = cmd.strip().lower()

    if cmd.startswith('hold_'):
        key = cmd[5:]
        with lock:
            if key not in held_keys:
                keyboard.press(key)
                held_keys.add(key)
                print(f"[HOLD] Key down: {key}")
            else:
                print(f"[HOLD] Key {key} already held, ignoring repeated hold command")

    elif cmd.startswith('release_'):
        key = cmd[8:]
        with lock:
            if key in held_keys:
                keyboard.release(key)
                held_keys.remove(key)
                print(f"[RELEASE] Key up: {key}")
            else:
                print(f"[RELEASE] Key {key} not held, ignoring release command")

    elif cmd.startswith('press_'):
        key = cmd[6:]
        keyboard.press(key)
        keyboard.release(key)
        print(f"[PRESS] Pressed key: {key}")

    else:
        print(f"[WARN] Unknown command: {cmd}")

def client_thread(conn, addr):
    print(f"[INFO] Connected by {addr}")
    with conn:
        while True:
            try:
                data = conn.recv(1024)
                if not data:
                    break
                command = data.decode('utf-8').strip()
                print(f"[RECV] {command}")
                handle_command(command)
                conn.sendall(b'OK')
            except ConnectionResetError:
                break
            except Exception as e:
                print(f"[ERROR] {e}")
                break
    print(f"[INFO] Disconnected: {addr}")

def main():
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)  # Allow immediate reuse of address
        try:
            s.bind((HOST, PORT))
        except OSError as e:
            print(f"[ERROR] Could not bind to {HOST}:{PORT} - {e}")
            return
        s.listen()
        print(f"[INFO] Listening on port {PORT}...")
        while True:
            conn, addr = s.accept()
            threading.Thread(target=client_thread, args=(conn, addr), daemon=True).start()

if __name__ == "__main__":
    main()
