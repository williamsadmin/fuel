# Fuel Tracker

Log fill-ups and see MPG, cost per mile and spending, per vehicle and per petrol station.
Live at https://fuel.williamsadmin.co.uk

- `index.html`: the whole app (plain HTML/CSS/JS, no build step).
- `db-setup.sql`: run once in the Supabase SQL editor to create the `fuel_` tables.
- `sw.js`, `manifest.webmanifest`, icons: let it install to a phone's home screen.

MPG is measured full tank to full tank: miles since the last full fill-up, over the
litres it took to fill back up (plus any top-ups in between). Cost per mile uses
what was paid for the fuel driven on, and that tank's MPG counts towards the station
it was bought from.
