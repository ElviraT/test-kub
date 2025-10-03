#!/usr/bin/env python3
from http.server import BaseHTTPRequestHandler, HTTPServer
import subprocess
import os
import webbrowser
import threading

PORT = 8000

class RequestHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/':
            self.send_response(200)
            self.send_header('Content-type', 'text/html')
            self.end_headers()
            with open('index.html', 'rb') as f:
                self.wfile.write(f.read())
        else:
            try:
                # Servir archivos estáticos (CSS, JS, etc.)
                with open(self.path[1:], 'rb') as f:
                    self.send_response(200)
                    if self.path.endswith('.css'):
                        self.send_header('Content-type', 'text/css')
                    elif self.path.endswith('.js'):
                        self.send_header('Content-type', 'application/javascript')
                    else:
                        self.send_header('Content-type', 'text/plain')
                    self.end_headers()
                    self.wfile.write(f.read())
            except:
                self.send_error(404, 'File Not Found: %s' % self.path)

    def do_POST(self):
        if self.path == '/run-exam':
            try:
                # Ejecutar el script del examen en segundo plano
                def run_exam():
                    try:
                        # Hacer el script ejecutable si no lo es
                        if not os.access('run-exam.sh', os.X_OK):
                            os.chmod('run-exam.sh', 0o755)
                        
                        # Obtener la ruta absoluta del script
                        script_path = os.path.abspath('run-exam.sh')
                        
                        # Ejecutar el script del examen en una nueva terminal
                        if os.name == 'posix':  # Linux/Unix
                            if os.path.exists('/usr/bin/gnome-terminal'):
                                subprocess.Popen(['gnome-terminal', '--', 'bash', '-c', f'cd "{os.getcwd()}" && bash "{script_path}"; read -p "Presiona Enter para cerrar esta ventana..."'])
                            elif os.path.exists('/usr/bin/konsole'):
                                subprocess.Popen(['konsole', '-e', f'bash -c "cd \"{os.getcwd()}\" && bash \"{script_path}\"; read -p \"Presiona Enter para cerrar esta ventana...\""'])
                            elif os.path.exists('/usr/bin/xterm'):
                                subprocess.Popen(['xterm', '-e', f'bash -c "cd \"{os.getcwd()}\" && bash \"{script_path}\"; read -p \"Presiona Enter para cerrar esta ventana...\""'])
                            else:
                                # Si no se encuentra ninguna terminal, intentar ejecutar directamente
                                subprocess.Popen(['bash', script_path], cwd=os.getcwd())
                        else:  # Windows
                            subprocess.Popen(['start', 'cmd', '/k', script_path], shell=True, cwd=os.getcwd())
                        
                        return True, "Examen iniciado correctamente"
                    except Exception as e:
                        error_msg = f"Error al ejecutar el examen: {str(e)}"
                        print(error_msg)
                        return False, error_msg
                
                # Iniciar el examen en un hilo separado
                import threading
                thread = threading.Thread(target=run_exam)
                thread.daemon = True
                thread.start()
                
                # Enviar respuesta de éxito
                self.send_response(200)
                self.send_header('Content-type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps({
                    'success': True,
                    'message': 'El examen se está iniciando en una nueva ventana.'
                }).encode())
                
            except Exception as e:
                # Enviar respuesta de error
                self.send_response(500)
                self.send_header('Content-type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps({
                    'success': False,
                    'message': f'Error al iniciar el examen: {str(e)}'
                }).encode())
            
            # Iniciar el examen en un hilo separado
            threading.Thread(target=run_exam).start()
        else:
            self.send_error(404, 'Not Found')

def run_server():
    server_address = ('', PORT)
    httpd = HTTPServer(server_address, RequestHandler)
    print(f'Servidor iniciado en http://localhost:{PORT}')
    print('Presiona Ctrl+C para detener el servidor')
    httpd.serve_forever()

if __name__ == '__main__':
    run_server()
