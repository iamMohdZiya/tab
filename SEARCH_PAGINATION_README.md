# Staff Directory Search & Pagination Documentation

## Overview
This document describes the search and pagination functionality for the Staff Directory feature. The implementation follows a clean multi-layer architecture with clear separation of concerns:

- **Presentation Layer (Web)**: Handles user interaction via Ext.JS grid with AJAX calls
- **Controller Layer**: Routes HTTP requests to business logic
- **Service Layer**: Contains business logic and data transformation
- **Data Access Layer (DAO)**: Manages database operations
- **Model**: Represents data objects

---

## Architecture Layers

### 1. **Presentation Layer** (`src/main/webapp/js/`)
**Files**: `tab3.js`, `searchHelper.js`

**Responsibilities**:
- Render the UI grid with search filters
- Handle user interactions (typing, clicking buttons)
- Send AJAX requests to the backend
- Display paginated results

**Key Components**:

#### Tab3.js
- Creates the Staff Directory grid view
- Configures search filters (Name, Staff Code, User Type)
- Sets up pagination toolbar
- Implements debounced search to optimize performance (500ms delay)
- Initializes the Ext.js Store with AJAX proxy

**Grid Features**:
- Page size: 10 records per page
- Search fields: Name (text), Staff Code (text), User Type (dropdown)
- Columns: Name, Code, User Type (badge), Phone, Department, Status (badge), Joining Date
- Clear button to reset all filters

#### SearchHelper.js
- `performSearch()`: Centralized search function
- Gathers filter values from UI components
- Clears existing filters
- Sets extra params on the store proxy
- Reloads data from page 1

**Debounce Implementation**:
```javascript
var searchDebounceTimer = null;
var DEBOUNCE_DELAY = 500; // milliseconds

function debouncedSearch() {
    clearTimeout(searchDebounceTimer);
    searchDebounceTimer = setTimeout(function() {
        SearchHelper.performSearch();
    }, DEBOUNCE_DELAY);
}
```

---

### 2. **Controller Layer** (`src/main/java/.../controller/`)
**File**: `StaffDirectoryRestController.java`

**Responsibilities**:
- Receive HTTP GET requests
- Validate and extract query parameters
- Delegate business logic to the Service layer
- Format and return JSON responses

**Endpoints**:

#### `GET /staff/search`
```
Parameters:
  - start (int, default: 0): Starting record index for pagination
  - limit (int, default: 10): Number of records to retrieve
  - name (String, optional): Filter by staff name (case-insensitive LIKE)
  - staffCode (String, optional): Filter by staff code
  - userType (String, optional): Filter by user type (Staff, Doctor, Consultant)

Response:
{
  "success": boolean,
  "totalCount": long,
  "data": [
    {
      "id": int,
      "name": string,
      "staffCode": string,
      "userType": string,
      "phone": string,
      "dept": string,
      "status": string,
      "joiningDate": "dd-MM-yyyy"
    }
  ]
}

Error Response:
{
  "success": false,
  "message": "Error fetching staff data: ...",
  "totalCount": 0,
  "data": []
}
```

#### `GET /staff/debug` (Backward Compatibility)
Returns 5 records without filters for debugging purposes.

**Key Features**:
- Exception handling with detailed error messages
- Cross-Origin Resource Sharing (CORS) enabled
- JSON response format
- Calls Service layer for data retrieval and formatting

---

### 3. **Service Layer** (`src/main/java/.../service/`)
**File**: `StaffDirectoryService.java`

**Responsibilities**:
- Execute business logic
- Transform data for UI consumption
- Handle date formatting
- Manage pagination calculations
- Bridge between Controller and DAO layers

**Methods**:

#### `getStaffList(int start, int limit, String name, String staffCode, String userType)`
**Description**: Retrieves paginated and filtered staff list from DAO
**Parameters**:
- `start`: Starting index (0-based)
- `limit`: Number of records to return
- `name`: Optional name filter
- `staffCode`: Optional staff code filter
- `userType`: Optional user type filter

**Returns**: `List<StaffDirectory>` - Raw staff data from database

---

#### `getStaffCount(String name, String staffCode, String userType)`
**Description**: Gets total count of staff matching filter criteria
**Parameters**:
- `name`: Optional name filter
- `staffCode`: Optional staff code filter
- `userType`: Optional user type filter

**Returns**: `long` - Total count for pagination

---

#### `getStaffDataForUi(int start, int limit, String name, String staffCode, String userType)`
**Description**: Transforms staff objects into UI-friendly format with date formatting
**Parameters**: Same as `getStaffList()`

**Returns**: `List<Map<String, Object>>` - Formatted data ready for JSON serialization

**Transformations**:
- Formats joining date to "dd-MM-yyyy" format
- Converts null dates to "-"
- Includes all necessary fields for grid display
- Handles null checks for robustness

**Example Output**:
```json
{
  "id": 1,
  "name": "John Doe",
  "staffCode": "STF001",
  "userType": "Doctor",
  "phone": "555-1234",
  "dept": "Cardiology",
  "status": "Confirmed",
  "joiningDate": "15-01-2023"
}
```

---

### 4. **Data Access Layer (DAO)** (`src/main/java/.../dao/`)
**Files**: `StaffDirectoryDAO.java` (Interface), `StaffDirectoryDAOImpl.java` (Implementation)

**Responsibilities**:
- Direct database interactions
- Execute SQL queries with Hibernate
- Apply filters and pagination
- Return raw data objects

**Interface Methods**:

#### `getStaffList(int start, int limit, String name, String staffCode, String userType)`
Executes parameterized query with:
- OFFSET and LIMIT for pagination
- WHERE clauses for filters (LIKE for name, exact match for code/type)
- Ordered results

---

#### `getStaffCount(String name, String staffCode, String userType)`
Returns count of matching records using COUNT(*) query

---

### 5. **Model** (`src/main/java/.../model/`)
**File**: `StaffDirectory.java`

**Represents**:
- Database table structure
- Core data attributes:
  - `id`: Primary key
  - `name`: Staff member name
  - `staffCode`: Unique staff identifier
  - `userType`: Type (Staff, Doctor, Consultant)
  - `phone`: Contact number
  - `dept`: Department name
  - `status`: Employment status
  - `joiningDate`: Date of joining (java.util.Date)

---

## Request Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│              PRESENTATION LAYER (Frontend)                   │
│  User enters search criteria → UI Grid (Ext.JS)             │
└─────────────────┬───────────────────────────────────────────┘
                  │ AJAX GET /staff/search?start=0&limit=10...
                  ▼
┌─────────────────────────────────────────────────────────────┐
│             CONTROLLER LAYER                                │
│  StaffDirectoryRestController.searchStaff()                 │
│  - Validates parameters                                      │
│  - Calls Service layer                                       │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│             SERVICE LAYER                                    │
│  StaffDirectoryService                                      │
│  - getStaffCount() → Service → DAO                          │
│  - getStaffDataForUi() → Formats with date & maps           │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│           DATA ACCESS LAYER (DAO)                           │
│  StaffDirectoryDAOImpl                                       │
│  - Executes Hibernate queries                               │
│  - Applies filters & pagination                             │
│  - Returns raw StaffDirectory objects                       │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│             DATABASE                                         │
│  staff_directory table with WHERE + OFFSET + LIMIT          │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼ Returns list + count
┌─────────────────────────────────────────────────────────────┐
│             SERVICE LAYER (Transforms)                      │
│  Date formatting: yyyy-MM-dd → dd-MM-yyyy                   │
│  Map transformation for JSON serialization                  │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│             CONTROLLER LAYER (Response)                     │
│  JSON Response: {success, totalCount, data[]}               │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  │ JSON Response
                  ▼
┌─────────────────────────────────────────────────────────────┐
│         PRESENTATION LAYER (Rendering)                      │
│  - Updates grid store with new data                         │
│  - Updates paging toolbar with totalCount                   │
│  - Renders rows with formatted values                       │
└─────────────────────────────────────────────────────────────┘
```

---

## Pagination Details

### Parameters
- **start**: Zero-based index of first record to return
  - Page 1: start=0
  - Page 2: start=10 (with limit=10)
  - Page 3: start=20 (with limit=10)
- **limit**: Number of records per page (default: 10)

### Calculation
```
Page Number = (start / limit) + 1
Total Pages = Math.ceil(totalCount / limit)
```

### Example
If `totalCount = 45` and `limit = 10`:
- Total Pages = 5
- Page 1: start=0, limit=10 → records 1-10
- Page 2: start=10, limit=10 → records 11-20
- Page 3: start=20, limit=10 → records 21-30
- Page 4: start=30, limit=10 → records 31-40
- Page 5: start=40, limit=10 → records 41-45

---

## Filter Implementation

### Name Filter (LIKE Search)
```sql
WHERE name LIKE '%{name}%' (case-insensitive)
```
- Partial matching supported
- Example: Search "john" matches "John Doe", "Johnny Smith"

### Staff Code Filter (Exact Match)
```sql
WHERE staffCode = '{staffCode}'
```
- Case-sensitive exact match
- Example: "STF001" will not match "stf001"

### User Type Filter (Exact Match)
```sql
WHERE userType = '{userType}'
```
- Valid values: "Staff", "Doctor", "Consultant"
- Case-sensitive

### Combined Filters
All filters use AND logic:
```sql
WHERE name LIKE '%{name}%' 
  AND staffCode = '{staffCode}' 
  AND userType = '{userType}'
```

---

## Performance Optimization

### 1. **Debounced Search**
- Prevents excessive API calls while typing
- Delay: 500ms
- Only searches after user stops typing for 500ms

### 2. **Pagination**
- Only loads requested page (10 records default)
- Reduces data transfer and rendering time

### 3. **Count Separate from Data**
- `getStaffCount()` returns only the total count
- Enables pagination without fetching all data

### 4. **Field Selection**
- Only relevant fields are returned
- Reduces JSON payload size

---

## Error Handling

### Controller Level
```java
try {
    // ... logic ...
} catch (Exception e) {
    response.put("success", false);
    response.put("message", "Error fetching staff data: " + e.getMessage());
    response.put("totalCount", 0);
    response.put("data", new ArrayList<>());
}
```

### Frontend Level
The Ext.JS grid will display "No records found" if data is empty or error occurs.

---

## Testing the Search & Pagination

### 1. **Test Basic Search**
```
GET /staff/search?start=0&limit=10&name=John
```
Expected: Returns staff with "John" in name

### 2. **Test Pagination**
```
GET /staff/search?start=10&limit=10
GET /staff/search?start=20&limit=10
```
Expected: Different records on each page

### 3. **Test Multiple Filters**
```
GET /staff/search?start=0&limit=10&name=John&staffCode=STF001&userType=Doctor
```
Expected: Only records matching all criteria

### 4. **Test Empty Results**
```
GET /staff/search?start=0&limit=10&name=NonExistent
```
Expected: Returns {success: true, totalCount: 0, data: []}

### 5. **Debug Endpoint**
```
GET /staff/debug
```
Expected: Returns 5 sample records for verification

---

## Configuration Files

### Spring Configuration
- **File**: `src/main/resources/applicationContext.xml`
- **File**: `src/main/resources/spring-config.xml`
- Defines service and DAO beans
- Configures transaction management

### Web Configuration
- **File**: `src/main/webapp/WEB-INF/web.xml`
- Maps requests to DispatcherServlet
- Configures servlet filters

### DWR Configuration
- **File**: `src/main/webapp/WEB-INF/dwr.xml`
- Direct Web Remoting configuration for legacy AJAX

---

## Build & Deployment

### Prerequisites
- Java 8+
- Maven 3.6+
- Application Server (Tomcat 9+)

### Build
```bash
mvn clean install
```

### Deploy
```bash
# Copy WAR to Tomcat webapps
cp target/TrainingAssignment-1.0-SNAPSHOT.war $CATALINA_HOME/webapps/seventab.war
```

### Access
```
http://localhost:8080/seventab
Navigate to Tab 3 for Staff Directory search
```

---

## Database Schema

### staff_directory Table
```sql
CREATE TABLE staff_directory (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    staffCode VARCHAR(50) NOT NULL UNIQUE,
    userType VARCHAR(50),
    phone VARCHAR(20),
    dept VARCHAR(100),
    status VARCHAR(50),
    joiningDate DATE
);

-- Recommended Indexes
CREATE INDEX idx_name ON staff_directory(name);
CREATE INDEX idx_staffCode ON staff_directory(staffCode);
CREATE INDEX idx_userType ON staff_directory(userType);
```

---

## Summary

This search and pagination system provides:
✅ Clean multi-layer architecture  
✅ Efficient pagination with offset/limit  
✅ Multiple filter options (name, code, type)  
✅ Debounced search for performance  
✅ Proper error handling and logging  
✅ Responsive UI with Ext.JS grid  
✅ Clear separation of concerns  
✅ Easy to test and maintain  

---

## Support & Troubleshooting

### Issue: Search returns no results
- Check database has staff records
- Verify filter criteria match exactly (case-sensitive for code/type)
- Test with name filter (LIKE is case-insensitive)

### Issue: Pagination toolbar shows 0 records
- Verify `totalCount` is returned correctly from Service
- Check DAO `getStaffCount()` implementation

### Issue: AJAX request 404
- Verify controller URL mapping: `/staff/search`
- Check web server context path (should be `/seventab`)

### Issue: Date format incorrect
- Verify SimpleDateFormat in Service: `"dd-MM-yyyy"`
- Check database stores dates correctly

---

**Last Updated**: February 14, 2026  
**Version**: 1.0  
**Author**: Development Team

