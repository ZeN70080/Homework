from flask import Flask, request
import os

app = Flask(__name__)

@app.route('/', methods=['GET', 'POST'])
def index():
    if request.method == 'POST':
        file = request.files.get('file')
        if file and file.filename:
            try:
                content = file.read()
                filename = file.filename
                
                try:
                    content_str = content.decode('utf-8')
                    file_type = 'text'
                except UnicodeDecodeError:
                    content_str = f"[Binary file - {len(content)} bytes]"
                    file_type = 'binary'
                
                return f'''
<!DOCTYPE html>
<html>
<head>
    <title>{filename}</title>
    <style>
        body {{ font-family: Arial; margin: 20px; background: #f5f5f5; }}
        .container {{ max-width: 800px; margin: auto; background: white; padding: 20px; border-radius: 8px; }}
        h1 {{ color: #333; text-align: center; }}
        .info {{ background: #f8f9fa; padding: 10px; border-radius: 4px; margin-bottom: 20px; }}
        .content {{ background: #fff; border: 1px solid #ddd; padding: 15px; border-radius: 4px; white-space: pre-wrap; font-family: monospace; }}
        a {{ color: #007bff; text-decoration: none; }}
    </style>
</head>
<body>
    <div class="container">
        <h1>{filename}</h1>
        <div class="info">File size: {len(content)} bytes | Type: {file_type}</div>
        <div class="content"><pre>{content_str}</pre></div>
        <div style="text-align: center; margin-top: 20px;"><a href="/">Upload another file</a></div>
    </div>
</body>
</html>
                '''
            except Exception as e:
                return f'''
<!DOCTYPE html>
<html>
<head>
    <title>Error</title>
    <style>
        body {{ font-family: Arial; margin: 20px; background: #f5f5f5; }}
        .container {{ max-width: 600px; margin: auto; background: white; padding: 20px; border-radius: 8px; }}
        h1 {{ color: #d32f2f; text-align: center; }}
        .error {{ background: #f8d7da; color: #721c24; padding: 15px; border-radius: 4px; }}
        a {{ color: #007bff; text-decoration: none; }}
    </style>
</head>
<body>
    <div class="container">
        <h1>Error</h1>
        <div class="error">
            <p><strong>Error:</strong> {str(e)}</p>
            <p><strong>File:</strong> {filename if 'filename' in locals() else 'Unknown'}</p>
        </div>
        <div style="text-align: center; margin-top: 20px;">
            <a href="/">Try again</a>
        </div>
    </div>
</body>
</html>
                '''
    
    return '''
<!DOCTYPE html>
<html>
<head>
    <title>File Viewer</title>
    <style>
        body {{ font-family: Arial; margin: 20px; background: #f5f5f5; }}
        .container {{ max-width: 400px; margin: auto; background: white; padding: 20px; border-radius: 8px; }}
        h1 {{ color: #333; text-align: center; }}
        form {{ text-align: center; }}
        input {{ margin: 10px 0; }}
        button {{ background: #007bff; color: white; padding: 10px 20px; border: none; border-radius: 4px; cursor: pointer; }}
    </style>
</head>
<body>
    <div class="container">
        <h1>File Viewer</h1>
        <form method="post" enctype="multipart/form-data">
            <input type="file" name="file" required>
            <br><br>
            <button type="submit">View File</button>
        </form>
    </div>
</body>
</html>
    '''

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
