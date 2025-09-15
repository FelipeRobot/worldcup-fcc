#!/bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Limpiar las tablas
echo $($PSQL "TRUNCATE teams, games")

# Función para insertar equipo si no existe
INSERT_TEAM() {
  local TEAM_NAME=$1
  # Verificar si el equipo ya existe
  TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM_NAME'")
  
  # Si no existe, insertarlo
  if [[ -z $TEAM_ID ]]
  then
    INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM_NAME')")
    if [[ $INSERT_TEAM_RESULT == "INSERT 0 1" ]]
    then
      echo "Inserted into teams, $TEAM_NAME"
    fi
  fi
}

# Primera pasada: insertar todos los equipos únicos
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Saltar la línea de encabezado
  if [[ $YEAR != "year" ]]
  then
    # Insertar equipo ganador si no existe
    INSERT_TEAM "$WINNER"
    # Insertar equipo oponente si no existe
    INSERT_TEAM "$OPPONENT"
  fi
done

# Segunda pasada: insertar todos los juegos
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Saltar la línea de encabezado
  if [[ $YEAR != "year" ]]
  then
    # Obtener IDs de los equipos
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    
    # Insertar el juego
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)")
    if [[ $INSERT_GAME_RESULT == "INSERT 0 1" ]]
    then
      echo "Inserted into games, $YEAR $ROUND $WINNER VS $OPPONENT, $WINNER_GOALS : $OPPONENT_GOALS"
    fi
  fi
done