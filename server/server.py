from flask import Flask, request, send_from_directory, jsonify
import os

app = Flask(__name__)
UPLOAD_FOLDER = "uploads"
os.makedirs(UPLOAD_FOLDER, exist_ok=True)

@app.route("/upload", methods=["POST"])
def upload_file():
    if "file" not in request.files:
        return jsonify({"error": "No file provided"}), 400
    file = request.files["file"]
    file.save(os.path.join(UPLOAD_FOLDER, file.filename))
    return jsonify({"message": "File uploaded successfully", "filename": file.filename}), 200

@app.route("/download/<filename>", methods=["GET"])
def download_file(filename):
    return send_from_directory(UPLOAD_FOLDER, filename)

@app.route("/files", methods=["GET"])
def list_files():
    files = os.listdir(UPLOAD_FOLDER)
    return jsonify({"files": files})

@app.route("/delete/<filename>", methods=["DELETE"])
def delete_file(filename):
    file_path = os.path.join(UPLOAD_FOLDER, filename)
    if os.path.exists(file_path):
        os.remove(file_path)
        return jsonify({"message": f"{filename} deleted"}), 200
    else:
        return jsonify({"error": "File not found"}), 404

@app.route("/rename", methods=["POST"])
def rename_file():
    data = request.get_json()
    old_name = data.get("oldName")
    new_name = data.get("newName")

    if not old_name or not new_name:
        return jsonify({"error": "Both oldName and newName required"}), 400

    old_path = os.path.join(UPLOAD_FOLDER, old_name)
    new_path = os.path.join(UPLOAD_FOLDER, new_name)

    if not os.path.exists(old_path):
        return jsonify({"error": "File not found"}), 404

    if os.path.exists(new_path):
        return jsonify({"error": "File with newName already exists"}), 400

    os.rename(old_path, new_path)
    return jsonify({"message": f"{old_name} renamed to {new_name}"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)