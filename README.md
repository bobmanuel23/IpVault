# IpVault Smart Contract

## Overview

IpVault is a Clarity smart contract for managing intellectual property rights on the blockchain. It enables creators to register, license, track, and monetize their works with transparent royalty distribution and dispute resolution. The system supports various content types including images, music, text, code, videos, and designs.

## Features

* **Intellectual Property Registration**
  Creators can register works with metadata, content hashes, and optional NFT linkage. Ownership can be fractionalized among multiple parties.

* **Ownership and Royalty Management**
  Supports fractional ownership, royalty sharing, and payments. Royalty distribution can include creators, collaborators, publishers, and labels.

* **Licensing System**
  Customizable license templates with parameters such as usage rights, fee structures, transferability, exclusivity, and territorial restrictions. Licenses can be free or paid.

* **Usage Tracking**
  Logs IP usage across platforms with cryptographic proof of usage. Supports verification by owners or creators. Tracks revenue generated for automatic royalty calculation.

* **Dispute Resolution**
  Records disputes with evidence, resolution status, and mediator involvement. Provides a framework for handling ownership or usage conflicts.

* **Derivative Works**
  Allows registering relationships between original and derivative works such as adaptations, translations, or remixes, with royalty percentages routed to original creators.

## Key Data Structures

* `ip-registrations`: Stores registered intellectual property with metadata and status.
* `ip-ownership`: Records ownership shares and history.
* `license-templates`: Defines reusable license templates.
* `granted-licenses`: Tracks issued licenses with terms and conditions.
* `ip-usage-logs`: Records usage instances with hashes and revenue data.
* `royalty-payments`: Manages license fees and royalty distributions.
* `ip-disputes`: Logs disputes and their resolutions.
* `derivative-works`: Maps original works to derivatives.

## Public Functions

* `register-ip`: Register a new intellectual property asset.
* `link-nft-to-ip`: Associate an NFT with a registered work.
* `create-license-template`: Create reusable license templates.
* `grant-free-license`: Issue a free license.
* `grant-paid-license`: Issue a paid license with fee transfer.
* `record-ip-usage`: Log an IP usage event.
* `record-usage-royalty`: Process royalty payments from usage revenue.
* `verify-ip-usage`: Verify and confirm recorded usage.

## Protocol Parameters

* `protocol-fee-percentage`: Default protocol fee (2.5%).
* `dispute-filing-fee`: Filing fee for disputes (1 STX).
* `mediation-address`: Address designated for mediation and fee collection.

## Use Cases

* Creators registering works and proving ownership.
* Licensing intellectual property for distribution, reproduction, or commercial use.
* Tracking and monetizing usage across platforms.
* Automating royalty sharing among multiple stakeholders.
* Handling disputes transparently with on-chain records.
* Registering and monetizing derivative works with royalty routing.
