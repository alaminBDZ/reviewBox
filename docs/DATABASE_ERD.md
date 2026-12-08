# 📐 ReviewBox Database ERD & Schema Specification

This document provides the complete Entity-Relationship Diagram (ERD) architecture for the ReviewBox database (Req #1).

---

## 🗄️ Database Entities & Relationships

```mermaid
erDiagram
    USER ||--o{ REVIEW : "posts"
    USER ||--o{ COMMENT : "writes"
    USER ||--o{ REACTION : "gives"
    REVIEW ||--o{ COMMENT : "contains"
    REVIEW ||--o{ REACTION : "has"
    PLACE ||--o{ REVIEW : "receives"

    USER {
        string uid PK
        string username UK
        string email
        string phone
        boolean isEmailVerified
        boolean isAdmin
        datetime createdAt
    }

    REVIEW {
        string id PK
        string userId FK
        string placeId FK
        string vendorName
        string category
        float stars
        string body
        string[] tags
        boolean isRequest
        datetime createdAt
    }

    COMMENT {
        string id PK
        string reviewId FK
        string userId FK
        string text
        string parentCommentId FK
        datetime createdAt
    }

    REACTION {
        string id PK
        string reviewId FK
        string userId FK
        string type
    }

    PLACE {
        string id PK
        string name
        string area
        string category
        float locationLat
        float locationLng
    }
```

---

## 📄 Scalable Export Files

- **LaTeX ERD Source File:** [`docs/ERD_Database_Diagram.tex`](ERD_Database_Diagram.tex)
- **Vector PDF Diagram File:** [`docs/ERD_Database_Diagram.pdf`](ERD_Database_Diagram.pdf)
