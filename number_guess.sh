#!/bin/bash
# script for a number guessing game
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

GUESS() {
  # function that compares a guess with a given target number
  if [[ -z $1 ]]
  then
    echo "Guess the secret number between 1 and 1000:"
  else
    echo $1
  fi
  read MY_GUESS
  #increment number of guesses
  NUMBER_OF_GUESSES=$(($NUMBER_OF_GUESSES + 1))

  if [[ ! $MY_GUESS =~ [0-9]+ ]]
  then
    # guess not a number
    GUESS "That is not an integer, guess again:"
  else
    if [[ $MY_GUESS -lt $TARGET ]]
    then
      # guess too low
      GUESS "It's higher than that, guess again:"
    elif [[ $MY_GUESS -gt $TARGET ]]
    then
      # guess too high
      GUESS "It's lower than that, guess again:"
    else
      # correct guess
      echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $TARGET. Nice job!"
    fi 
  fi 
}

#read username
echo "Enter your username:"
read USERNAME

#Check username exists
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")

if [[ -z $USER_ID ]]
then
  # add username to database
  ADD_USERNAME_RESULT=$($PSQL "INSERT INTO users(username) VALUES ('$USERNAME');")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")
else
  # display user stats
  USER_STATS=$($PSQL "SELECT COUNT(*), MIN(no_guesses) FROM games LEFT JOIN users USING(user_id) WHERE username='$USERNAME' GROUP BY user_id;")
  IFS='|' read NO_GAMES BEST_GAME <<< $USER_STATS
  echo "Welcome back, $USERNAME! You have played $NO_GAMES games, and your best game took $BEST_GAME guesses."
fi

TARGET=$((1 + $RANDOM % 1000))
NUMBER_OF_GUESSES=0
GUESS
ADD_GAME_TO_TABLE_RESULT=$($PSQL "INSERT INTO games(user_id, no_guesses) VALUES ($USER_ID, $NUMBER_OF_GUESSES);")