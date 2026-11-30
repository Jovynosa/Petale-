# PETALÉ Flower Ordering and Management System

An end-to-end student project for a small flower shop, built around the confirmed Service Management track. It includes a customer storefront, bouquet customization and cart, delivery or pickup checkout, order tracking, accounts, and an administrator desk for orders, products, inventory, customers, and completed sales.

The visual direction uses the Petalé palette: olive `#8E9546`, avocado `#BBCA6F`, primrose `#E9E29B`, tuff bush `#F2CFBB`, strawberry milk `#F1B4AF`, and camaron pink `#F28892`. The supplied bouquet photographs are used as the catalog. The supplied sticker collages inform small butterfly, flower, and stitched-label accents. No generated flower photography is included.

The storefront now includes flower collections, occasion shopping, Korean-boutique-inspired wedding/event packages, custom bouquet and contact inquiries, and richer bouquet personalization (size, wrap, ribbon, add-ons, and note). Inquiries are saved to the MySQL `inquiries` table and are visible to authorized staff in Admin → Inquiries.

## Run it locally

Requirements: Node.js 18+ and MySQL 8+.

1. Create the database and tables, then load the starter bouquets and options:

   PowerShell:

   ```powershell
   Get-Content -Raw .\database.sql | mysql -u root -p
   ```

   macOS/Linux shell:

   ```bash
   mysql -u root -p < database.sql
   ```

2. Copy `.env.example` to `.env`, then set the MySQL password, a long session secret, and a strong admin password. Keep `.env` private.

3. Install dependencies and create the administrator account:

   ```bash
   npm install
   npm run seed:admin
   npm run dev
   ```

4. Open `http://localhost:3000`.

## Deploy with Railway

The project includes `railway.json` for the Node service. In a Railway project, create a MySQL service and connect the GitHub repository as a separate app service. Add these app-service variables using Railway's references to the MySQL service:

```text
MYSQLHOST=${{MySQL.MYSQLHOST}}
MYSQLPORT=${{MySQL.MYSQLPORT}}
MYSQLUSER=${{MySQL.MYSQLUSER}}
MYSQLPASSWORD=${{MySQL.MYSQLPASSWORD}}
MYSQLDATABASE=${{MySQL.MYSQLDATABASE}}
```

Set `NODE_ENV=production`, a unique `SESSION_SECRET` with at least 32 random characters, `ADMIN_NAME`, `ADMIN_EMAIL`, and a strong `ADMIN_PASSWORD` of at least 12 characters. Keep these values in Railway's private Variables panel, never in GitHub. The deployment command initializes the schema and starter catalog, creates or updates the shop admin, and starts the app. The `/api/health` endpoint is used for the service health check.

For a static VS Code Live Server preview, open `index.html` at the Live Server URL. The catalog and inquiry forms still render, but database-backed orders, accounts, admin actions, and inquiry persistence require the Express server and MySQL.

If MySQL is not connected, the storefront still opens with the supplied bouquet catalog. Orders, registration, and shop management then use this browser’s local storage as a presentation/demo mode; they are not shared with other devices. Connect MySQL for shared, persistent data. A demo-only browser admin login is `admin@petale.local` / `PetaleAdmin!2026`; configure a real account with `.env` and `npm run seed:admin` before using the database-backed admin desk.

## Customer workflows

- Browse all seven bouquets by category or search.
- Open a bouquet to choose wrapping, add-ons, quantity, and a personal message.
- Add bouquets to the persistent bag and place a delivery or pickup order.
- See the order number immediately and follow Pending → Confirmed → Preparing → Completed on the tracking page.
- Register or log in to attach orders to a customer account.
- Payment is arranged directly with the shop; no payment gateway was part of the agreed scope.

## Shop administrator

Use the “Shop admin” footer link, then log in with the configured admin account. The desk includes summary cards, recent orders, product details editing and creation, inventory adjustments, order-status updates, customer records, sales from completed orders, and an authorized inquiry inbox for Wedding and Custom Bouquet messages. Confirming an order deducts its bouquet quantities from inventory. Completing it adds a sales record.

## Project structure

```text
public/
  assets/garden/     Renaissance garden hero and section photography
  assets/weddings/   supplied bridal bouquet photography for Weddings & Events
  assets/products/   supplied bouquet photos
  assets/decor/      supplied whimsical sticker sheets
  app.js             customer and admin interactions
  styles.css         responsive Petalé UI
index.html
server.js            Express REST API and session auth
database.sql         MySQL tables and starter catalog
scripts/seed-admin.js
```

## Academic rubric alignment

- **Functionality:** working storefront, customization, bag, checkout, accounts, tracking, and admin CRUD/status workflows.
- **Design:** responsive layout, consistent palette, readable controls, and the supplied product photos.
- **Creativity:** personalized bouquet details, add-ons, stock-aware ordering, hand-lettered scrapbook accents, and order progress tracking.
- **Service Management:** customer service, order processing, inventory oversight, service delivery, customer records, and completed sales.
- **Technical:** semantic HTML, responsive CSS, JavaScript, Express REST endpoints, MySQL relationships, password hashing, and session-based admin protection.
- **Presentation:** sample bouquet catalog and a repeatable customer-to-admin order workflow. Seed prices and inventory are starter values and should be confirmed with the real shop before presenting as actual retail prices.

## Notes

- Product names, prices, and stock quantities are proposed sample catalog values because the photos were supplied without a price list. The administrator can edit prices and stock; confirm all retail amounts with the shop.
- The homepage hero uses `public/assets/garden/garden-hero.jpg`, selected from the supplied garden references for its Renaissance arches, sun rays, and readable dark composition. Additional garden images are available in `public/assets/garden/`.
- The nine newly clarified bridal photographs are kept separately in `public/assets/weddings/` and are used only by the wedding packages and bridal gallery. Garden photographs stay in `public/assets/garden/` for backgrounds and atmosphere.
- The checkout records the requested date and fulfillment method. The shop confirms availability and updates the order status; delivery fees and payment collection are outside this starter scope.
- For a real public deployment, replace the development session store with a persistent session store, use HTTPS, and set unique production secrets.
