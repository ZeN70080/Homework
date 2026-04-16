from flask import Flask, render_template, request, url_for

app = Flask(__name__)

@app.route("/")
def home():
    return render_template("home.html")

@app.route("/countries")
def countries():
    places = [
        "Japan – Tokyo",
        "Iceland – Blue Lagoon",
        "Italy – Venice",
        "USA – Grand Canyon",
        "Australia – Great Barrier Reef"
    ]
    return render_template("countries.html", places=places)

@app.route("/contact", methods=["GET", "POST"])
def contact():
    message = ""
    if request.method == "POST":
        name = request.form.get("name")
        email = request.form.get("email")
        text = request.form.get("text")
        message = f"Thank you, {name}! We will contact you soon."
    return render_template("contact.html", message=message)

if __name__ == "__main__":
    app.run(debug=True)
