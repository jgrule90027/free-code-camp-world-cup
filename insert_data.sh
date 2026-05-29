#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# Get team_id for team_name
GET_TEAM_ID() {
  local team_name="$1"
  local result=$($PSQL "SELECT team_id FROM teams WHERE name = '$team_name'")
  if [[ -z $result ]]
  then
    INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams (name) VALUES ('$team_name')")
    result=$($PSQL "SELECT team_id FROM teams WHERE name = '$team_name'")
  fi
  echo $result
}

# add records to games table from rows in games.csv
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
    if [[ $YEAR != "year" ]]
    then
        WINNER_ID=$(GET_TEAM_ID "$WINNER")
        OPPONENT_ID=$(GET_TEAM_ID "$OPPONENT")
        INSERT_GAME_RESULT=$($PSQL "INSERT INTO GAMES (
                year,
                round,
                winner_id,
                opponent_id,
                winner_goals,
                opponent_goals
            )
            VALUES (
                $YEAR,
                '$ROUND',
                $WINNER_ID,
                $OPPONENT_ID,
                $WINNER_GOALS,
                $OPPONENT_GOALS
            )")
    fi
done
