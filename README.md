# E-commerce Project - Oracle Database Version

This project is now configured to run using **Oracle Database** and **SQL*Plus**.

## Prerequisites
- **Node.js** installed.
- **Oracle Database** installed (Express Edition/XE, Standard, or Enterprise).
- **SQL*Plus** or **Oracle SQL Developer**.

---

## 1. Database Setup (SQL*Plus)
1. Open your terminal and connect to your Oracle instance:
   ```bash
   sqlplus username/password@localhost:1521/xe
   ```
2. Run the provided Oracle setup script:
   ```sql
   @setup_oracle.sql
   ```
   - This script creates the tables using Oracle syntax (IDENTITY columns, VARCHAR2, etc.) and inserts sample data.
   - It also handles the `USER` reserved keyword by using double quotes.

---

## 2. Backend Setup
1. Navigate to the `dbms_backend` folder.
2. Install the Oracle database driver:
   ```bash
   npm install oracledb
   ```
3. Open `server.js` and update the `dbConfig` (lines 13-17) with your actual Oracle credentials:
   ```javascript
   const dbConfig = {
     user: "YOUR_USERNAME",
     password: "YOUR_PASSWORD",
     connectString: "localhost:1521/xe"
   };
   ```
4. Start the server:
   ```bash
   node server.js
   ```
   - You should see: `Server running on port 3000 (Oracle mode)`.

---

## 3. Frontend Setup
1. The frontend remains the same (static HTML).
2. Open `dbms_frontend/login.html` in your browser.
3. Test credentials:
   - **Email:** `alice@gmail.com`
   - **Password:** `alice123`

---

## Technical Changes for Oracle
- **Queries:** SQL queries now use `:1`, `:2` bind variables instead of `?`.
- **Reserved Keywords:** The `user` table is queried as `"USER"` to avoid Oracle reserved word conflicts.
- **Case Sensitivity:** Oracle returns column names in UPPERCASE. The backend automatically converts these to lowercase before sending them to the frontend to maintain compatibility.
- **Auto-Increment:** Use `GENERATED ALWAYS AS IDENTITY` for primary keys.
