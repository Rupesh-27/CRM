# Inzovate Technologies - Basic CRM (Customer Relationship Management System)

A complete, modern, responsive, full-stack Customer Relationship Management (CRM) web application designed for **Inzovate Technologies**, a software development and IT consulting firm.

---

## 1. System Architecture & Features

The application provides two completely separated experiences:
1. **Internal CRM Dashboard**: For company employees (Administrator, Sales Manager, Sales Executives) to manage customer profiles, sales opportunities/leads, follow-ups, converted deals, client projects, and business reports.
2. **Customer Portal**: For external clients to register, log in, track their project delivery progress and milestones in real time, view assigned sales executive contact info, and submit new service enquiries.

```
                    ┌───────────────────────────┐
                    │  React.js Frontend (Vite) │
                    │   - Internal CRM Portal   │
                    │   - Customer Portal       │
                    └─────────────┬─────────────┘
                                  │ REST APIs (Bearer JWT)
                                  ▼
                    ┌───────────────────────────┐
                    │ Spring Boot 3 / Java 21   │
                    │   - Controller Layer      │
                    │   - Service Layer         │
                    │   - Security & JWT Filter │
                    │   - JPA Repository Layer  │
                    └─────────────┬─────────────┘
                                  │ JDBC / Hibernate
                                  ▼
                    ┌───────────────────────────┐
                    │   PostgreSQL 18 Database  │
                    │   (crm_db)                │
                    └───────────────────────────┘
```

---

## 2. Technology Stack & Versions

- **Backend**:
  - Java 21 (LTS)
  - Spring Boot 3.3.5
  - Spring Security with Stateless JWT (`io.jsonwebtoken:jjwt:0.12.6`)
  - Spring Data JPA & Hibernate 6.5
  - Bean Validation (`jakarta.validation`)
  - PostgreSQL Driver (`org.postgresql:postgresql`)
  - OpenAPI 3.0 / Swagger UI (`org.springdoc:springdoc-openapi-starter-webmvc-ui:2.6.0`)
  - Apache Maven 3.9+
- **Frontend**:
  - React 18
  - Vite 5
  - Tailwind CSS 3.4
  - React Router DOM 6.28
  - Axios 1.7
  - Lucide React Icons
- **Database**:
  - PostgreSQL 18 on port `5432`

---

## 3. Project Directory Structure

```
d:\Projects\CRM
├── backend/
│   ├── pom.xml                               # Maven project dependencies
│   └── src/
│       ├── main/
│       │   ├── java/com/abctech/crm/
│       │   │   ├── CrmApplication.java       # Spring Boot main class
│       │   │   ├── config/                   # SecurityConfig, OpenApiConfig, DataInitializer
│       │   │   ├── controller/               # Auth, Customer, Lead, FollowUp, Deal, Project, Reports
│       │   │   ├── dto/                      # Requests, responses and dashboard DTOs
│       │   │   ├── entity/                   # JPA Entity models & Enums
│       │   │   ├── exception/                # GlobalExceptionHandler & custom exceptions
│       │   │   ├── repository/               # Spring Data JPA repositories
│       │   │   ├── security/                 # JwtTokenProvider, JwtAuthenticationFilter, UserPrincipal
│       │   │   └── service/                  # Business logic services
│       │   └── resources/
│       │       └── application.properties    # PostgreSQL and JWT settings
│       └── test/                             # Automated Spring Boot integration tests
├── frontend/
│   ├── package.json                          # Frontend dependencies & scripts
│   ├── vite.config.js                        # Vite config with API proxy
│   ├── tailwind.config.js                    # Tailwind styling configuration
│   └── src/
│       ├── api/axios.js                      # Axios instance with JWT interceptor
│       ├── context/AuthContext.jsx           # Global authentication state
│       ├── components/                       # Layouts, Navbar, Sidebar, Modals, Badges
│       ├── pages/
│       │   ├── auth/                         # EmployeeLogin, CustomerLogin, CustomerRegister
│       │   ├── internal/                     # Dashboard, Customers, Leads, Follow-ups, Deals, Projects, Reports, Employees
│       │   └── customer/                     # CustomerDashboard, Profile, Enquiries, Projects
│       └── routes/ProtectedRoute.jsx         # Role-based route authorization guards
├── database_setup.sql                        # Standalone PostgreSQL DDL schema
├── CRM_Postman_Collection.json               # Full Postman API testing collection
└── README.md                                 # Documentation & Runbook
```

---

## 4. User Roles & Permission Matrix

| Feature / Module | ADMIN | MANAGER | SALES EXECUTIVE | CUSTOMER |
| :--- | :---: | :---: | :---: | :---: |
| **Complete CRM Dashboard** | Yes | Yes (Team) | Yes (Personal) | Customer Portal only |
| **Employee Management** | Full CRUD | No | No | No |
| **Customer Management** | Full CRUD | View & Edit | Assigned Only | Own profile only |
| **Lead Management** | View & Assign | View & Assign | Assigned Only | Submit enquiries |
| **Lead Status Workflow** | Full | Full | Full | View status |
| **Lead Conversion to Won Deal** | Yes | Yes | Yes | No |
| **Follow-up Management** | All | All | Assigned | No |
| **Deals & Revenue Tracking** | All | All | Assigned | No |
| **Customer Project Tracking** | Create & Update | Create & Update | Update Progress | View own projects |
| **Sales & Lead Analytics** | Full | Full | Personal only | No |

---

## 5. Seeded Demo Accounts

The system automatically initializes seed data on startup with pre-configured accounts:

| Role | Email | Password | Scope |
| :--- | :--- | :--- | :--- |
| **Administrator** | `admin@abctech.com` | `admin123` | Full system access, employee admin, reports |
| **Sales Manager** | `manager@abctech.com` | `manager123` | Team performance, lead assignment, reports |
| **Sales Executive 1** | `john.sales@abctech.com` | `sales123` | Assigned leads, follow-ups, deals |
| **Sales Executive 2** | `emily.sales@abctech.com` | `sales123` | Assigned leads, follow-ups, deals |
| **Customer Account** | `client@acmecorp.com` | `client123` | Acme Corporation Customer Portal |

---

## 6. How to Run the Application Locally

### Step 1: PostgreSQL Database Setup
Ensure PostgreSQL is running on `localhost:5432`.
The application connects to `crm_db` with username `postgres` and password `root` (or as configured in `application.properties`):
```sql
CREATE DATABASE crm_db;
```
*(The schema and seed records are automatically generated on first boot).*

### Step 2: Start the Spring Boot Backend
Open a terminal in `d:\Projects\CRM\backend` and run:
```bash
mvn clean spring-boot:run
```
The backend starts on `http://localhost:8080`.
- **Swagger / OpenAPI Documentation**: `http://localhost:8080/swagger-ui.html`
- **OpenAPI Schema**: `http://localhost:8080/api-docs`

### Step 3: Start the React Frontend
Open a second terminal in `d:\Projects\CRM\frontend` and run:
```bash
npm run dev
```
The application will launch on `http://localhost:3000`.

- **Employee Portal**: Navigate to `http://localhost:3000/login`
- **Customer Portal**: Navigate to `http://localhost:3000/customer/login` or register at `http://localhost:3000/customer/register`

---

## 7. Postman API Testing Instructions

A ready-to-import Postman collection is located at:
`d:\Projects\CRM\CRM_Postman_Collection.json`

### Import into Postman:
1. Open Postman, click **Import**, and select `CRM_Postman_Collection.json`.
2. Run `1. Authentication -> Employee Login (Admin)`:
   - Extract the `accessToken` from the response and set it in your Postman Environment variable `token`.
3. Test protected endpoints:
   - `GET /api/v1/dashboard/admin`
   - `GET /api/v1/customers`
   - `POST /api/v1/leads`
   - `POST /api/v1/leads/1/convert`
   - `GET /api/v1/reports/sales`
4. Test Customer Portal:
   - Run `Customer Login` (`client@acmecorp.com` / `client123`), update `token`, and test `/api/v1/customer/profile` and `/api/v1/customer/projects`.

---

## 8. Production Deployment Guide

### Backend Deployment (e.g. Render / AWS Elastic Beanstalk / Docker):
1. Build the production jar:
   ```bash
   mvn clean package -DskipTests
   ```
2. Set environment variables on your cloud provider:
   - `SPRING_DATASOURCE_URL`: `jdbc:postgresql://<host>:5432/<db_name>`
   - `SPRING_DATASOURCE_USERNAME`: `<db_user>`
   - `SPRING_DATASOURCE_PASSWORD`: `<db_password>`
   - `APP_JWT_SECRET`: Base64 256-bit secure key
3. Run container or JVM:
   ```bash
   java -jar target/crm-backend-1.0.0.jar
   ```

### Frontend Deployment (e.g. Vercel / Netlify):
1. Build the production assets:
   ```bash
   npm run build
   ```
2. Deploy the generated `dist/` directory.
3. Configure URL rewrite rule (`/* -> /index.html`) for single-page routing.
