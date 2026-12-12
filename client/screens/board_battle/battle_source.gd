class_name BattleSource
extends RefCounted

## De onde a tela da luta tira as respostas (tutorial/02): `data` é o `BoardTurn`.

const NOT_AVAILABLE := "Essa luta não está disponível."


func start() -> Result:
	return Result.failure(NOT_AVAILABLE)


func act(_body: Dictionary) -> Result:
	return Result.failure(NOT_AVAILABLE)
