<div align="center">

  <!-- Logo / Banner Placeholder -->
  <img src="https://via.placeholder.com/120x120/4A2C2A/F8F5F2?text=KOHI" alt="Kohi Logo" width="100" height="100" style="border-radius: 20px;" />

  # ☕ Kohi — Specialty Coffee Shop Mobile App
  
  **A clean, minimalist, and aesthetic mobile experience crafted for coffee lovers.**

  <!-- Badges -->
  <p>
    <img src="https://img.shields.io/badge/Platform-iOS%20%7C%20Android-4A2C2A?style=for-the-badge&logo=apple&logoColor=white" alt="Platform" />
    <img src="https://img.shields.io/badge/Design-UI%2FUX%20Only-8C6239?style=for-the-badge&logo=figma&logoColor=white" alt="UI/UX Design" />
    <img src="https://img.shields.io/badge/Status-Completed-D4C4B7?style=for-the-badge" alt="Status" />
  </p>

  <p align="center">
    <a href="#-about-the-project">About</a> •
    <a href="#-key-features">Features</a> •
    <a href="#-design-system">Design System</a> •
    <a href="#-user-flow">User Flow</a> •
    <a href="#-screenshots">Screenshots</a>
  </p>

</div>

---

## 📖 About The Project

**Kohi** is a customer-centric mobile application UI/UX concept designed for modern specialty coffee shops. Focusing on simplicity, warmth, and an effortless ordering experience, Kohi allows customers to browse artisanal brews in a clean **2×2 grid layout**, customize their drinks, and seamlessly apply exclusive **vouchers** at checkout.

> *"Crafted with warm espresso tones, clean whitespace, and aesthetic typography to bring the cozy café atmosphere right into your pocket."*

---

## ✨ Key Features

* **🛍️ Streamlined Customer Journey:** Focused exclusively on the customer experience—from discovery to order pickup.
* **🎛️ Clean 2×2 Menu Grid:** Visually appealing 2-column product catalog featuring high-resolution photography, clear pricing, and quick-add buttons.
* **🎟️ Exclusive Vouchers & Rewards:** Dedicated promo hub allowing users to claim, manage, and apply discount vouchers seamlessly during checkout.
* **☕ Drink Customization:** Intuitive size, temperature (Hot/Iced), milk alternative, and sweetness level selectors.
* **🧾 Minimalist Cart & Checkout:** Distraction-free summary screen with real-time price updates and voucher calculations.

---

## 🎨 Design System

The visual identity of **Kohi** is built around warmth, clarity, and modern elegance.

### Color Palette

| Role | Color Name | Hex | Preview |
| :--- | :--- | :--- | :--- |
| **Primary Accent** | Deep Espresso | `#4A2C2A` | ![#4A2C2A](https://via.placeholder.com/20/4A2C2A/000000?text=+) |
| **Secondary Accent** | Roasted Caramel | `#8C6239` | ![#8C6239](https://via.placeholder.com/20/8C6239/000000?text=+) |
| **Primary Neutral** | Warm Cream | `#F8F5F2` | ![#F8F5F2](https://via.placeholder.com/20/F8F5F2/000000?text=+) |
| **Secondary Neutral**| Soft Latte | `#EAE3DC` | ![#EAE3DC](https://via.placeholder.com/20/EAE3DC/000000?text=+) |
| **Text / Dark** | Charcoal Bean | `#1E1B18` | ![#1E1B18](https://via.placeholder.com/20/1E1B18/000000?text=+) |

### Typography
* **Headings:** *Playfair Display* / *Cormorant Garamond* (Aesthetic Serif for an editorial, artisanal feel)
* **Body & UI Elements:** *Plus Jakarta Sans* / *Inter* (Clean Sans-Serif for maximum readability)

---

## 🗺️ Customer User Flow

```mermaid
graph LR
    A[Splash / Onboarding] --> B[Home & 2x2 Menu Grid]
    B --> C[Product Customization]
    C --> D[Shopping Cart]
    D --> E{Apply Voucher?}
    E -- Yes --> F[Select Voucher]
    F --> G[Checkout & Payment]
    E -- No --> G
    G --> H[Order Confirmation]
```

---

## 📱 Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center"><b>Home & 2×2 Menu</b></td>
      <td align="center"><b>Drink Details</b></td>
      <td align="center"><b>Voucher Hub</b></td>
      <td align="center"><b>Checkout</b></td>
    </tr>
    <tr>
      <td><img src="https://via.placeholder.com/220x440/F8F5F2/4A2C2A?text=Home+2x2+Grid" alt="Home Screen" width="200"/></td>
      <td><img src="https://via.placeholder.com/220x440/F8F5F2/4A2C2A?text=Product+Detail" alt="Product Detail" width="200"/></td>
      <td><img src="https://via.placeholder.com/220x440/F8F5F2/4A2C2A?text=Voucher+Screen" alt="Voucher Screen" width="200"/></td>
      <td><img src="https://via.placeholder.com/220x440/F8F5F2/4A2C2A?text=Checkout+Screen" alt="Checkout Screen" width="200"/></td>
    </tr>
  </table>
</div>

*(Note: Replace the placeholder image links above with your actual UI mockup screenshots stored in your repository's `/assets` folder.)*

---

## 📂 Repository Structure

```text
kohi-mobile-app/
├── assets/
│   ├── mockups/          # High-resolution UI screens
│   └── logo/             # Brand identity & icons
├── design-files/         # Figma / Sketch / Adobe XD source files
└── README.md             # Project documentation
```

---

## 🤝 Contact & Credits

Designed with ☕ and passion.  
Feel free to reach out or explore the design files!

* **Designer:** [Your Name](https://github.com/yourusername)
* **Dribbble / Behance:** [Your Portfolio Link](https://behance.net)