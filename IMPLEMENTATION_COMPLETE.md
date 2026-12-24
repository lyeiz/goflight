# Customer Service & AI Assistant Module

Documentation for the integrated Customer Service and AI Travel Assistant features in **Go Flight**.

## Overview

The support module provides 24/7 self-service guidance and direct contact channels inside the mobile app:

1. **AI Assistant Service** (`lib/services/ai_assistant_service.dart`)
   - Singleton `ChangeNotifier` managing conversation history and loading states.
   - Keyword-driven intent detection across 11 travel support categories: Flights & Schedules, Booking, Payments, Cancellations & Refunds, E-Tickets, Baggage, Flight Status, Account & Profile, Promos, Travel Insurance, and Technical Support.

2. **AI Travel Assistant Chat** (`lib/pages/ai_chat_page.dart`)
   - Real-time chat interface with timestamps, category badges, quick-reply suggested questions, and history reset.

3. **Contact Support Hub** (`lib/pages/contact_support_page.dart`)
   - Direct access to **WhatsApp Chat**, **24-Hour Call Center**, **Email Support Form** (generating a support ticket ID), and **AI Travel Assistant**.
