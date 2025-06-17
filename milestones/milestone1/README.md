# Milestone 1: Database Requirements & Conceptual Design  (15 points)

The goal of this milestone is to create a detailed technical document that outlines the initial design and structure 
of your database system. In this milestone, we will focus on understanding the client's or user's needs. 
These needs will be turned into use cases that engineers can work with, which will then help define 
the database requirements. Keep in mind that this document will be read by both technical 
and non-technical team members, such as CEOs, CTOs, Project Managers, Founders, Engineers, and Testers.

In this milestone, extensive research is expected. It is essential for students to thoroughly research their chosen 
database topic to create good use cases that will define the services your database system will provide to the end user. 
See also the examples provided in class for guidance.

## Milestone 1: Table of Contents

1. [Cover Page](head1)
2. [Table of Contents](#head2)
3. [Project Description](#head3)
4. [Functional Database Requirements](#head4)
5. [Non-Functional Database Requirements](#head5)
6. [Conceptual Design: Entity Relationship Diagram (ERD)](#head6)
7. [Entity Set Description](#head7)
6. [Grading Rubrics](#head7)
7. [Submission Guidelines](#head8)

---

## <a id="head1"></a> Cover Page 

Your document's cover page should include the title of your project (e.g., Library Management System), your name, 
student ID, GitHub username, and a version history table like the example shown below.

### E-Commerce Website Backend
**Name:** Weiping Wu  
**Student ID:** 924356430  
**GitHub Username:** wei12f8158


| Milestone | Date Submitted |
|----------|----------------|
| M1       | 06/16/2025     |

---

## <a id="head2"></a> Table of Contents 

A technical document like this one is read by both technical and non-technical people, such as CEOs, founders, and 
engineers. Some readers may want to quickly access specific sections of this milestone and skip others. 
Including a table of contents with clickable links and page numbers will help them navigate the document more easily. 

Below you can find a snapshot example:

```
               Table of Contents
             
1. Cover page                                 page 1 
2. Table of Contents                          page 2 
3. Project Description                        page 3
4. Functional Requirements                    pages 4-8
5. Non-Functional Requirements                pages 8-12
```
---

## <a id="head3"></a> Project Description (2 points)

In this section, you will create a comprehensive description of your database system project idea. 
Keep in mind that this is a high-level overview, as the full scope of your database system is not yet defined. 
Use the following guidelines to write your product description in paragraph form.

+ Motivation
The growth of online shopping has made e-commerce websites critical for business success. However, many small to mid-sized vendors lack scalable, feature-rich backends that can handle inventory, payments, user behavior, and analytics efficiently.

+ High-Level Overview
This system is a backend database for an e-commerce platform. It will manage product catalogs, customer accounts, orders, inventory, payment tracking, and reviews. The backend will also log transactions and support administrative operations such as promotions and fraud detection.

+ Unique Features
•	Support for multi-vendor architecture.
•	Embedded recommendation system using purchase history.
•	Fine-grained role-based access control for admin, vendors, and customers.
•	Real-time stock tracking and automatic alerts for low inventory.
•	Review flagging and spam detection logic.

+ Who Would Benefit
•	Shopify: Could use this backend model to expand support for vendor-level analytics.
•	Etsy: Can leverage better support for role-specific permissions and multi-party inventory handling.

---

## <a id="head4"></a> Functional Database Requirements (2 points)

Functional requirements focus on the services provided to meet the needs of the database users. 

These are the hard constraints students must meet in this section:
+ Students MUST provide at least 20 entities. 
+ Every entity must contain at least 3 functional requirements. 
+ All the functional requirements must be grouped by the entity that performs the action
+ Students must cover in their functional requirements the following entity relationships:
  + Many-to-Many 
  + One-to-One 
  + Many-to-One 
  + One-to-Many 
  + ISA 
  + Aggregation 
  + Recursive

The following are examples of functional database requirements for a library database management system.

1. User
	•	A user shall register with a unique email.
	•	A user shall have only one profile.
	•	A user can place multiple orders.

2. UserProfile
	•	A user profile shall contain full name and contact info.
	•	A user profile shall be linked to only one user.
	•	A user profile shall be editable by the associated user only.

3. Customer (ISA of User)
	•	A customer shall have loyalty points.
	•	A customer shall be allowed to maintain a wishlist.
	•	A customer shall have access to their own order history.

4. Vendor (ISA of User)
	•	A vendor shall be associated with multiple products.
	•	A vendor shall be verified before becoming active.
	•	A vendor can run promotions for their products.

5. Address
	•	An address shall have a unique ID.
	•	An address shall belong to a city, state, and country.
	•	An address can be shared among multiple users.

6. Product
	•	A product shall have a unique SKU.
	•	A product shall belong to one or more categories.
	•	A product may be out of stock.

7. Category
	•	A category shall have a unique name.
	•	A category may have one parent category.
	•	A category may include many products.

8. Cart
	•	A cart shall be assigned to one customer.
	•	A cart may include multiple items.
	•	A cart may be emptied when an order is placed.

9. CartItem (Associative)
	•	A cart item shall be uniquely identified by cart ID and product ID.
	•	A cart item shall record the quantity of the product.
	•	A cart item shall update if the quantity changes.

10. Order
	•	An order shall belong to one customer.
	•	An order shall include one or more order items.
	•	An order shall store the total amount and status.

11. OrderItem (Associative)
	•	An order item shall be linked to one order and one product.
	•	An order item shall record quantity and price at the time of order.
	•	An order item shall be immutable after payment is processed.

12. Payment
	•	A payment shall be linked to one order.
	•	A payment shall have a transaction ID.
	•	A payment shall have a status: pending, failed, or completed.

13. Role
	•	A role shall have a unique name.
	•	A role can be assigned to multiple users.
	•	A role shall define permission levels for users.

14. UserRole (Associative)
	•	A user role shall be linked to a user and a role.
	•	A user role shall include a start date.
	•	A user may have multiple roles simultaneously.

15. Wishlist
	•	A wishlist shall be owned by a customer.
	•	A wishlist may contain multiple products.
	•	A wishlist shall be deletable by the owner.

16. WishlistItem (Associative)
	•	A wishlist item shall record which product is added to which wishlist.
	•	A wishlist item shall include the date it was added.
	•	A wishlist item shall be removable by the customer.

17. Review
	•	A review shall be written by a customer.
	•	A review shall be linked to one product.
	•	A review shall contain a rating and comment.

18. Promotion
	•	A promotion shall be owned by a vendor.
	•	A promotion shall apply to one or more products.
	•	A promotion shall have start and end dates.

19. Invoice
	•	An invoice shall be generated for each order.
	•	An invoice shall include the billing and shipping address.
	•	An invoice shall be downloadable as a PDF.

20. SearchHistory
	•	A search history record shall belong to one user.
	•	A search history record shall store the query string.
	•	A search history record shall include a timestamp.

21. ReturnRequest
	•	A return request shall be associated with a completed order.
	•	A return request shall have a status (pending, approved, rejected).
	•	A return request shall include customer comments.

## <a id="head5"></a> Non-functional Database Requirements (1 point)

Non-functional database requirements focus on the constraints and properties of the database system. These requirements 
are grouped by categories (for more details, refer to your class notes and slides).

Students MUST provide at least three non-functional requirements for each of the following categories:
 
 + Performance
 + Security
 + Scalability 
 + Capability
 + Environmental
 + Coding Standard
 + Storage 
 + Privacy. 

The following are some examples of non-functional requirements for the categories of Performance, Storage and Security

1. Performance
	•	The system shall support up to 1000 concurrent users.
	•	Queries for product search shall return results within 2 seconds.
	•	The system shall support ACID-compliant transactions for all financial operations.
	•	Bulk upload operations shall be completed within 5 minutes for up to 10,000 products.

2. Security
	•	All passwords shall be stored using bcrypt encryption with salt.
	•	Only authenticated users shall be able to access cart and order functionality.
	•	Vendors shall only have access to their own inventory and sales data.
	•	The system shall implement role-based access control (RBAC) for all admin and user operations.

3. Scalability
	•	The backend shall support horizontal scaling using container orchestration (e.g., Docker/Kubernetes).
	•	The database shall handle 1 million+ product entries without performance degradation.
	•	The system shall support multi-region deployment for latency optimization.
	•	Caching layers (e.g., Redis) shall be used to improve scalability of frequently accessed data.

4. Capability
	•	The system shall allow for batch processing of orders during flash sales.
	•	The system shall integrate with multiple payment gateways (e.g., Stripe, PayPal).
	•	The system shall support multi-language product descriptions for global use.
	•	The platform shall provide real-time inventory updates across users and vendors.

5. Environmental
	•	The system shall minimize energy use by deploying to green cloud providers where available.
	•	Scheduled batch processes shall run during non-peak hours to reduce power load.
	•	The application architecture shall support carbon footprint monitoring tools.
	•	Data centers used must support renewable energy offsets where possible.

6. Coding Standards
	•	All code shall follow PEP-8 (Python) or Google JavaScript Style Guide depending on language.
	•	Code shall be reviewed via pull requests with at least one peer approval before merge.
	•	Linting tools (e.g., ESLint, Flake8) shall be enforced in CI/CD pipelines.
	•	Test coverage shall be greater than 90% for all critical modules (orders, payments, auth).

7. Storage
	•	Each product shall consume less than 10 KB of storage including metadata and image references.
	•	The system shall archive inactive user data after 12 months of inactivity.
	•	The system shall support persistent storage of all orders and transactions for at least 7 years.
	•	Product images and invoices shall be stored via external blob storage with indexed references.

8. Privacy
	•	All user data shall be stored in compliance with GDPR and CCPA standards.
	•	Customers shall be able to request data deletion from the system.
	•	Only minimum necessary data shall be collected during registration.
	•	User PII (personally identifiable information) shall be encrypted at rest and in transit.

# <a id="head6"></a> Conceptual Design: Entity Relationship Diagram (ERD) (8 points)

Create an Entity Relationship Diagram (ERD) that represents the conceptual high-level design of your relational database
system. This ERD must be created using a software tool that supports diagram creation. For this section, you ***MUST*** 
use [draw.io](https://www.draw.io). ***Note: Hand-drawn diagrams are not allowed.***

> **Note:** As discussed in class, there are several ways to design an ER diagram.
The two most popular notations are Chen's notation and Crow's Foot notation.
While many academic books still use Chen's notation,
it is rarely used in the software industry because it doesn't support some concepts of modern databases.
In this class, we will use Crow's Foot notation, as it has become the standard for modern databases.

Once the ERD is completed, save it as `erd.drawio` and upload it into in this directory.
Additionally, your ERD must be exported (e.g., PDF, PNG, JPG) and embedded into the technical document created 
for Milestone 1. Screenshots of your ERD are also acceptable, as long as the image is readable and of high quality. 

> **If we cannot read your ERD, or your ERD has fewer than 20 entities, no credit will be given for this section**

Here’s an example of how to create an ERD based on the functional requirements 
provided in Section IV of Milestone 1:


<img src="../res/example_erd.png" alt="ERD"/>

---

## <a id="head7"></a> Entity Set Description (2 points)

This section **MUST** be completed after you complete your ERD because most of the associative entity sets will be 
identified only when the ERD is being implemented. 

When describing your entity sets keep in mind the following policies: 

 - Clearly state whether they are strong or weak 
 - Each entity set must have all the key attributes and at least three non-key attributes. 
 + The attributes must be defined by their domain and type. Below are examples of entity descriptions. 
 + Associative entities must have meaningful names (e.g., avoid names like 'has') include attributes that provide meaningful information to the user, not just keys.

Here’s an example of how to describe several entity sets based on the functional requirements 
provided in Section IV of Milestone 1:

1. User (Strong)
	•	user_id: numeric, primary key
	•	email: alphanumeric, unique
	•	password: alphanumeric
	•	created_at: datetime

2. UserProfile (Weak)
	•	user_id: numeric, primary key and foreign key (references User)
	•	full_name: alphanumeric
	•	dob: date
	•	phone: alphanumeric
	•	address_id: numeric, foreign key (references Address)

3. Address (Strong)
	•	address_id: numeric, primary key
	•	street: alphanumeric
	•	city: alphanumeric
	•	state: alphanumeric
	•	country: alphanumeric
	•	zip: numeric

4. Customer (Weak, ISA of User)
	•	customer_id: numeric, primary key and foreign key (references User)
	•	loyalty_points: numeric

5. Vendor (Weak, ISA of User)
	•	vendor_id: numeric, primary key and foreign key (references User)
	•	shop_name: alphanumeric
	•	verified: boolean

6. Role (Strong)
	•	role_id: numeric, primary key
	•	name: alphanumeric, unique

7. UserRole (Associative)
	•	user_id: numeric, composite primary key and foreign key (references User)
	•	role_id: numeric, composite primary key and foreign key (references Role)
	•	assigned_on: date

8. SearchHistory (Strong)
	•	search_id: numeric, primary key
	•	user_id: numeric, foreign key (references User)
	•	query_string: alphanumeric
	•	timestamp: datetime

9. Cart (Strong)
	•	cart_id: numeric, primary key
	•	customer_id: numeric, foreign key (references Customer)

10. CartItem (Associative)
	•	cart_id: numeric, composite primary key and foreign key (references Cart)
	•	product_id: numeric, composite primary key and foreign key (references Product)
	•	quantity: numeric

11. Wishlist (Strong)
	•	wishlist_id: numeric, primary key
	•	customer_id: numeric, foreign key (references Customer)

12. WishlistItem (Associative)
	•	wishlist_id: numeric, composite primary key and foreign key (references Wishlist)
	•	product_id: numeric, composite primary key and foreign key (references Product)
	•	added_on: date

13. Product (Strong)
	•	product_id: numeric, primary key
	•	vendor_id: numeric, foreign key (references Vendor)
	•	sku: alphanumeric, unique
	•	name: alphanumeric
	•	price: numeric
	•	stock: numeric
	•	category_id: numeric, foreign key (references Category)

14. Category (Strong, Recursive)
	•	category_id: numeric, primary key
	•	name: alphanumeric
	•	parent_id: numeric, foreign key (self-referencing to category_id)

15. Promotion (Strong)
	•	promotion_id: numeric, primary key
	•	vendor_id: numeric, foreign key (references Vendor)
	•	discount_percent: numeric
	•	start_date: date
	•	end_date: date

16. Order (Strong)
	•	order_id: numeric, primary key
	•	customer_id: numeric, foreign key (references Customer)
	•	total_amount: numeric
	•	status: alphanumeric
	•	order_date: datetime

17. OrderItem (Associative)
	•	order_id: numeric, composite primary key and foreign key (references Order)
	•	product_id: numeric, composite primary key and foreign key (references Product)
	•	quantity: numeric
	•	price_at_order: numeric

18. Payment (Strong)
	•	payment_id: numeric, primary key
	•	order_id: numeric, foreign key (unique, references Order)
	•	transaction_id: alphanumeric
	•	status: alphanumeric
	•	timestamp: datetime

19. Invoice (Strong)
	•	invoice_id: numeric, primary key
	•	order_id: numeric, foreign key (unique, references Order)
	•	billing_address: alphanumeric
	•	shipping_address: alphanumeric
	•	pdf_url: alphanumeric
	•	generated_at: datetime

20. ReturnRequest (Strong)
	•	return_id: numeric, primary key
	•	order_id: numeric, foreign key (references Order)
	•	status: alphanumeric
	•	comments: alphanumeric
	•	submitted_at: datetime

21. Review (Strong)
	•	review_id: numeric, primary key
	•	customer_id: numeric, foreign key (references Customer)
	•	product_id: numeric, foreign key (references Product)
	•	rating: numeric
	•	comment: alphanumeric
	•	created_at: datetime

***Note: Give meaningful names to your entities and attributes. For example, 'rid' is not an appropriate attribute name for the role ID.***

# <a id="head8"></a> Grading Rubrics 

The following grading rubrics will be used by the TA and the instructor to evaluate the work submitted by students in 
this milestone:

1. ***Completion of Sections***
    
   + All sections of this milestone must be fully completed. Incomplete work or assignments that do not strictly 
     follow the submission guidelines will receive a non-passing grade for this milestone. No exceptions.
   
2. ***AI Detection***

   + Work flagged by our AI detection tools will receive a temporary grade of zero until the issue is resolved. 
   If compelling evidence indicates that the work was created by AI tools like ChatGPT, we will follow university 
   policies regarding academic dishonesty.

3. ***Final Grades***

   + Once a grade is assigned to a milestone, it will not be changed unless the TA or the instructor made an error 
     during the grading process. Read the syllabus policies regarding grade appeal for more details.

4. ***Late Submissions***

   + Late work is not accepted. No exceptions

## Detailed Section Grading

Our TAs will use these grading rubrics to grade your milestone.

### Cover Page and Table of Contents
- These components must be fully completed. If not, you will receive a friendly reminder to correct them for the next milestone.

### Project Description (2 points)
- (-2 point) for no work or incomplete work
- (-0.5 points) for a project description that doesn't clearly state the motivations based on your research
- (-0.5 points) for missing a high-level, non-technical description of your database system
- (-0.5 points) for not describing the unique features (high level only)
- (-0.5 points) for not identifying at least two existing software tools/products that would benefit from your system


### Functional Database Requirements (2 point)
- (-2 point) for no work or incomplete work
- (-1 point) for fewer than 20 entities or entities with fewer than 3 functional requirements
- (-0.5 points) if functional requirements are not grouped by entity
- (-0.5 points) for often missing required cardinalities (e.g., many, one, multiple, at least one ...)

### Non-Functional Requirements (1 point)
- (-1 point) for no work or incomplete work
- (-0.5 points) Non-functional requirements not grouped by category, or missing mandatory categories
- (-0.5 points) Any category containing fewer than three non-functional requirements

### Conceptual Design: Entity Relationship Diagram (ERD) (8 points)
- **This section is critical and heavily weighted**. ERD will account for a larger portion of the milestone grade.
- (-8 points) for:
  - No work or incomplete work
  - Submitted work that is not an ERD (e.g., other diagrams not covered in class)
  - The ERD is based on a different system or set of entities unrelated to the work done so far
  - Fewer than 20 entities (remember, at least 20 entities is a **mandatory requirement**)
  - AI auto-generated diagrams. Do not risk it, they are super easy to be spot.
- (-1 point) Missing or incorrect Many-to-Many relationship
- (-1 point) Missing or incorrect One-to-Many or Many-to-One relationships
- (-1 point) Missing or incorrect One-to-One relationship
- (-1 point) Missing or incorrect ISA (Specialization or Generalization) relationship
- (-1 point) Missing or incorrect Aggregation relationship
- (-1 point) Missing or incorrect Recursive relationship
- (-1 point) Entities are often designed with the wrong type (e.g., marked as weak instead of strong) and/or a relationship 
             between two entity sets is missing the relation. (e.g., entity A and B connected directly without a relation)
- (-1 point) Weak keys (FKs) are often missing or misplaced

**Note:** the concept of 'Often' will be applied under the discretion of the grader. But, the rule of thumb is that if the 
mistake is recurring, then points will be deducted

### Entity Set Description (2 points)
- (-2 points) for no work or incomplete work
- (-0.5 point) if the entity type (strong or weak) is not defined
- (-0.5 point) if entities' domains are not stated clearly
- (-0.5 point) if entities (often) have fewer than three attributes or/and the associative entities do not have meaningful names
- (-0.5 point) if key attributes (PK, FK, UQ) are not clearly defined 

### Extra Credit Opportunity (2 points)
- (+2 points) for exceptional work in the ERD design.

> **Grading rubrics are applied consistently to ensure fairness for all students. Every student's work is evaluated according to the same criteria outlined in the rubrics. This approach helps maintain objectivity and transparency in the grading process.**


---

# <a id="head9"></a> Submission Guidelines

Please carefully follow these submission guidelines for this milestone:

- **PDF Submission:** Upload a PDF file named `m1.pdf` into this directory with your work for Milestone 1. Only PDF files will be considered for grading. Submissions in any other format will not be graded.

- **ERD Files:** Upload a file named `erd.drawio`. This file is not an XML file; it is native to the Draw.io program and is used to verify that you are the owner of this work. When you click on the file (with the Draw.io app installed), it should open in the app with your work. Avoid uploading files in the format `erd.drawio.xml` as no credit will be given for this section.

- **On Canvas:** Use the assignment submission link to provide a URL that links directly to the Milestone 1 folder in your repository. Broken links will not receive credit for this milestone, as we won’t be able to locate your work if the link is broken.


> **These submission guidelines are essential to ensure fair and consistent grading for everyone. It is crucial that 
your submission strictly follows these instructions. Failure to comply with these guidelines may result in a significant
deduction of points.** 
   
---

🎉 Congrats on completing the first milestone! You're officially 20% closer to database greatness! 🚀🎓 Keep up the awesome work! 💪

   
