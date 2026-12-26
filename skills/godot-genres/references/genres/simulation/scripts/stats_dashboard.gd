class_name StatsDashboard
extends Control

@export var graph_history_hours := 24
var income_history: Array[float] = []
var expense_history: Array[float] = []

func record_financial_tick(income: float, expenses: float) -> void:
    income_history.append(income)
    expense_history.append(expenses)
    
    # Keep last N entries
    while income_history.size() > graph_history_hours:
        income_history.pop_front()
        expense_history.pop_front()
    
    queue_redraw()

func _draw() -> void:
    # Draw income/expense graph
    draw_line_graph(income_history, Color.GREEN)
    draw_line_graph(expense_history, Color.RED)

func draw_line_graph(values: Array[float], line_color: Color) -> void:
    if values.size() < 2:
        return
    var max_val: float = maxf(values.max(), 1.0)
    var points := PackedVector2Array()
    var step_x: float = size.x / maxf(float(values.size() - 1), 1.0)
    for i in range(values.size()):
        var px: float = float(i) * step_x
        var py: float = size.y - (values[i] / max_val) * size.y
        points.append(Vector2(px, py))
    draw_polyline(points, line_color, 2.0)
