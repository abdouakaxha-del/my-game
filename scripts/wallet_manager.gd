extends Node

signal balance_changed(currency: String, new_amount: int)

var balances: Dictionary = {
    "gold": 100,
    "cash": 0,
    "diamond": 0
}

func earn(currency: String, amount: int) -> void:
    if not balances.has(currency):
        return
    balances[currency] += amount
    balance_changed.emit(currency, balances[currency])

func spend(currency: String, amount: int) -> bool:
    if not balances.has(currency):
        return false
    if balances[currency] < amount:
        return false
    balances[currency] -= amount
    balance_changed.emit(currency, balances[currency])
    return true

func get_balance(currency: String) -> int:
    return balances.get(currency, 0)
