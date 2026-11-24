import os
from flask import Flask, request, session, redirect
from markupsafe import escape
from pymongo import MongoClient

app = Flask(__name__)

# Must be the same on every pod, so it comes from the environment
app.secret_key = os.environ.get("SECRET_KEY", "dev-only-change-me")


def get_client():
    uri = os.environ.get("DB_URI")

    # Local development: no DB_URI set, use local MongoDB
    if not uri:
        return MongoClient("mongodb://localhost:27017/")

    # Atlas connection string, passed in from the Kubernetes Secret
    return MongoClient(uri)


client = get_client()
db = client[os.environ.get("DB_NAME", "myshop")]
products_collection = db["products"]

PRODUCTS = [
    {"id": 1, "name": "Nike Shoe", "price": 50000},
    {"id": 2, "name": "T-Shirt", "price": 15000},
    {"id": 3, "name": "Bag", "price": 25000},
    {"id": 4, "name": "Sneakers", "price": 45000},
    {"id": 5, "name": "Hoodie", "price": 30000},
    {"id": 6, "name": "Jeans", "price": 28000},
    {"id": 7, "name": "Baseball Cap", "price": 8000},
    {"id": 8, "name": "Wrist Watch", "price": 60000},
    {"id": 9, "name": "Sunglasses", "price": 12000},
    {"id": 10, "name": "Backpack", "price": 35000},
    {"id": 11, "name": "Smartphone", "price": 250000},
    {"id": 12, "name": "Laptop", "price": 450000},
    {"id": 13, "name": "Wireless Earbuds", "price": 35000},
    {"id": 14, "name": "Smart Watch", "price": 80000},
    {"id": 15, "name": "Bluetooth Speaker", "price": 28000},
    {"id": 16, "name": "Power Bank", "price": 18000},
    {"id": 17, "name": "Tablet", "price": 180000},
    {"id": 18, "name": "Gaming Mouse", "price": 15000},
    {"id": 19, "name": "Mechanical Keyboard", "price": 32000},
    {"id": 20, "name": "Phone Charger", "price": 6000},
]

# Seed products without creating duplicates, even if several workers start at once
for item in PRODUCTS:
    products_collection.update_one(
        {"id": item["id"]}, {"$setOnInsert": item}, upsert=True
    )


@app.route("/")
def home():
    products = list(products_collection.find().sort("id", 1))
    parts = ["<h1>My Simple Shop</h1>"]
    for p in products:
        name = escape(p["name"])
        price = p["price"]
        pid = p["id"]
        parts.append(
            "<p>" + str(name) + " - " + str(price)
            + " <a href='/product/" + str(pid) + "'>View</a></p>"
        )
    parts.append("<a href='/cart'>View Cart</a>")
    return "".join(parts)


@app.route("/product/<int:id>")
def product(id):
    p = products_collection.find_one({"id": id})
    if p is None:
        return "Product not found", 404
    name = escape(p["name"])
    price = p["price"]
    pid = p["id"]
    parts = [
        "<h1>" + str(name) + "</h1>",
        "<p>Price: " + str(price) + "</p>",
        "<form action='/add-to-cart' method='post'>",
        "<input type='hidden' name='id' value='" + str(pid) + "'>",
        "<button>Add to Cart</button></form>",
        "<a href='/'>Back</a>",
    ]
    return "".join(parts)


@app.route("/add-to-cart", methods=["POST"])
def add_to_cart():
    if "cart" not in session:
        session["cart"] = []
    session["cart"].append(int(request.form["id"]))
    session.modified = True
    return redirect("/cart")


@app.route("/cart")
def cart():
    cart_ids = session.get("cart", [])
    parts = ["<h1>Your Cart</h1>"]
    total = 0
    for pid in cart_ids:
        p = products_collection.find_one({"id": pid})
        if p is None:
            continue
        parts.append("<p>" + str(escape(p["name"])) + " - " + str(p["price"]) + "</p>")
        total += p["price"]
    parts.append("<h3>Total: " + str(total) + "</h3>")
    parts.append("<a href='/'>Continue Shopping</a>")
    return "".join(parts)


if __name__ == "__main__":
    # Local use only. In the container, gunicorn imports "app" directly.
    app.run(debug=True)
