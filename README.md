# Australian Weather Dashboard

A Ruby on Rails application that shows the daily minimum and maximum temperature,
rainfall and mean humidity for Australian locations over the last 7 days and the
next 7 days, using data from the free [Open-Meteo](https://open-meteo.com/) API.

## Requirements

- Ruby 4.0.6 (see `.ruby-version`) with Bundler
- An internet connection (the weather is downloaded from Open-Meteo)

## Running the application

From the unzipped project folder:

```bash
bundle install          # install the gems listed in Gemfile.lock
ruby bin/rails db:setup # create the SQLite database and load the demo accounts and 9 locations
ruby bin/rails server   # start the app, then open http://localhost:3000
```

Sign in with one of the demo accounts:

| Role | Email | Password |
| Admin | admin@weather.test | Password123! |
| Viewer| viewer@weather.test | Password123! |

The dashboard downloads a location's weather automatically when it is missing or
more than 6 hours old. Administrators can also refresh, add, edit and delete locations.

## Other commands

```bash
ruby bin/rails forecasts:refresh   # download the weather for every location
ruby bin/rails forecasts:benchmark # compare sequential and threaded downloads
bundle exec rspec                  # run the automated tests
bundle exec rubocop                # check the code style
```
