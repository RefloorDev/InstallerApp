# Payment Eligibility — Parent Staff Requirements

## Overview

When a **Parent Staff** installer logs in to the Installer App, specific UI sections must be hidden to restrict access to payment-related screens. A "Parent Staff" is an installer whose `SalespersonID` is referenced as `Parent_Staff__c` in one or more child staff records in Salesforce.

---

## Requirements

### Screens / Elements to hide for Parent Staff

| # | Location | Element |
|---|----------|---------|
| a | Main Page → Installation / Services tab | **Labor Bill** button |
| b | Main Page tab bar | **Payment Eligibility** tab |
| c | Installer Details page | **5. Labor Bill** button |
| d | Installer Details → Complete Installation flow | **Invoice Details** dialog (skipped entirely) |

---

## API Details

### Salesforce Object
- **Object:** `i360__Staff__c`
- **Field:** `Parent_Staff__c`

### Determining Parent Staff Status
After login, call the `GetStaff` endpoint with the logged-in installer's `SalespersonID`. If the response contains **any records**, the current user is a Parent Staff.

### Endpoint

```
GET https://dev.myx.ac/I360/GetStaff/refloor_auth={token}/{staffId}?instance=sandbox
```

**Example:**
```
https://dev.myx.ac/I360/GetStaff/refloor_auth=cmVmbG9vcmxsYy1XSDhaQjcuNjRXS09EOjE2MDczZmQ1LTE4M2QtNDQzNS04MTZjLWFhMGVmODNlY2ZkYw==/a0jPZ000002XfjIYAS?instance=sandbox
```

**Sample Response (child staff records):**
```json
[
  {
    "id": "a0jPZ000002g2AjYAI",
    "name": "Edward Phillips - Wealthy Within LLC",
    "i360__Active__c": "Active",
    "i360__Email__c": "wealthywithinllc@yahoo.com",
    "parent_Staff__c": "a0jPZ000002XfjIYAS"
  }
]
```

If the array is **non-empty** → logged-in user is a Parent Staff → `isParentStaff = true`.

**Get all staff (no filter):**
```
https://dev.myx.ac/I360/GetStaff/refloor_auth={token}?instance=sandbox
```

---

## Implementation Details

### Files Changed

| File | Change |
|------|--------|
| `lib/model/user_data.dart` | Added `bool isParentStaff` field |
| `lib/model/user_data.g.dart` | Updated generated serialization for `isParentStaff` |
| `lib/repositories/end_point/end_point.dart` | Added `getStaff(staffId)` endpoint |
| `lib/repositories/dashboard/dashboard_api.dart` | Added `getStaff()` abstract + implementation |
| `lib/pages/login/bloc/login_bloc.dart` | After login: calls `GetStaff`, sets `isParentStaff`, persists to DB |
| `lib/pages/dashboard/bloc/dashboard_bloc.dart` | Added `isParentStaffStream` BehaviorSubject; emits after user load |
| `lib/pages/installer/bloc/installer_bloc.dart` | Added `isParentStaff` field; loaded from UserDataStore in `_loadUserFlags()` |
| `lib/pages/dashboard/dashboard_page.dart` | Payment Eligibility tab hidden via `StreamBuilder<bool>` on `isParentStaffStream` |
| `lib/pages/dashboard/widget/item_installation.dart` | Labor Bill button hidden if `bloc?.isParentStaff == true` |
| `lib/pages/installer/installer_details.dart` | Labor Bill button hidden; Invoice dialog skipped for parent staff |

### Data Flow

```
Login
 └── LoginBloc.navigateData()
      ├── AuthenticateStaff API → UserData (SalespersonID)
      ├── GetStaff API (staffId = SalespersonID)
      │    └── response.isNotEmpty → isParentStaff = true
      └── UserDataStore.insert(userData)  ← persisted to local DB

App Launch / Dashboard
 └── DashboardBloc.setListeners()
      └── UserDataStore.getUser() → user.isParentStaff
           └── _isParentStaff BehaviorSubject.add(isParentStaff)
                └── dashboard_page.dart StreamBuilder → hides tab

Installer Details
 └── InstallerDetailsBloc._loadUserFlags()
      └── UserDataStore.getUser() → isParentStaff
           ├── installer_details.dart: hides Labor Bill button
           └── installer_details.dart: skips invoiceFullDialog → goes directly to CompleteInstallation
```

---

## Behavior Summary

| User Type | Payment Eligibility Tab | Labor Bill (Main) | Labor Bill (Details) | Invoice Dialog |
|-----------|------------------------|-------------------|----------------------|----------------|
| Regular Installer | ✅ Visible | ✅ Visible | ✅ Visible | ✅ Shown |
| **Parent Staff** | ❌ Hidden | ❌ Hidden | ❌ Hidden | ❌ Skipped |

---

## Notes

- `isParentStaff` is persisted to the local SQLite database via `UserDataStore`, so the flag is preserved across app restarts without re-fetching.
- The `GetStaff` call is made **once at login** and stored. If staff hierarchy changes, the user must log out and log back in.
- The `GetStaff` API call failure is handled gracefully — defaults `isParentStaff = false` so regular installers are unaffected.
