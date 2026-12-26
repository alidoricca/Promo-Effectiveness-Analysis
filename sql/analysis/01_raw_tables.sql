-- 01  Raw tables for the Dominick's movement and product files
-- Every column is text, so no source value changes on the way in.
-- Import the CSV files after this, for example with Import/Export Data in pgAdmin:
--   wtna.csv, wsdr.csv, wlnd.csv        into the movement tables
--   upctna.csv, upcsdr.csv, upclnd.csv  into the product tables

CREATE TABLE raw_tuna_movement (
    store TEXT, upc TEXT, week TEXT, move TEXT, qty TEXT, price TEXT,
    sale TEXT, profit TEXT, ok TEXT, price_hex TEXT, profit_hex TEXT
);

CREATE TABLE raw_tuna_upc (
    com_code TEXT, upc TEXT, descrip TEXT, size TEXT, "case" TEXT, nitem TEXT
);

CREATE TABLE raw_sdr_movement (
    store TEXT, upc TEXT, week TEXT, move TEXT, qty TEXT, price TEXT,
    sale TEXT, profit TEXT, ok TEXT, price_hex TEXT, profit_hex TEXT
);

CREATE TABLE raw_sdr_upc (
    com_code TEXT, upc TEXT, descrip TEXT, size TEXT, "case" TEXT, nitem TEXT
);

CREATE TABLE raw_lnd_movement (
    store TEXT, upc TEXT, week TEXT, move TEXT, qty TEXT, price TEXT,
    sale TEXT, profit TEXT, ok TEXT, price_hex TEXT, profit_hex TEXT
);

CREATE TABLE raw_lnd_upc (
    com_code TEXT, upc TEXT, descrip TEXT, size TEXT, "case" TEXT, nitem TEXT
);
