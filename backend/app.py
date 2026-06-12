from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

"""

Grammar: 
E → T + E
E → T
T → i

"""

# ACTION table: state -> {terminal: action}
# Actions: ('shift', state), ('reduce', production_number), ('accept',)
# ACTION table
ACTION = {
    0: {'i': ('shift', 3)},
    1: {'$': ('accept',)},
    2: {'+': ('shift', 4), '$': ('reduce', 2)},
    3: {'i': ('reduce', 3), '+': ('reduce', 3), '$': ('reduce', 3)},
    4: {'i': ('shift', 3)},
    5: {'$': ('reduce', 1)},
}

# GOTO table
GOTO = {
    0: {'E': 1, 'T': 2},
    4: {'E': 5, 'T': 2},
}

# Productions
productions = {
    1: ('E', 3),   # E → T + E
    2: ('E', 1),   # E → T
    3: ('T', 1),   # T → i
}


# SLR(1) Parsing function
def slr_parse(input_string):

    input_string = input_string.replace("id", "i")

    input_string += '$'   # End marker
    stack = [0]           # Initialize stack with state 0
    i = 0
    steps = []

    while True:
        state = stack[-1]
        symbol = input_string[i]

        if symbol not in ACTION[state]:
            steps.append({
                "stack": stack.copy(),
                "input": input_string[i:],
                "action": "ERROR"
            })
            return {"accepted": False, "steps": steps}

        action = ACTION[state][symbol]

        # SHIFT
        if action[0] == 'shift':
            steps.append({
                "stack": stack.copy(),
                "input": input_string[i:],
                "action": f"Shift {symbol}"
            })
            stack.append(action[1])
            i += 1

        # REDUCE
        elif action[0] == 'reduce':
            prod_no = action[1]
            lhs, rhs_len = productions[prod_no]

            steps.append({
                "stack": stack.copy(),
                "input": input_string[i:],
                "action": f"Reduce {lhs}"
            })

            for _ in range(rhs_len):
                stack.pop()

            stack.append(GOTO[stack[-1]][lhs])

        # ACCEPT
        elif action[0] == 'accept':
            steps.append({
                "stack": stack.copy(),
                "input": "$",
                "action": "ACCEPT"
            })
            return {"accepted": True, "steps": steps}

# Flask route

@app.route("/parse", methods=["POST"])
def parse():
    data = request.get_json()
    input_string = data.get("input", "")
    return jsonify(slr_parse(input_string))


# Run Flask

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
