# Gavl

## Overview

**Gavl** is a decentralized auction platform built on the Stacks blockchain that enables transparent, trustless auctions for digital assets. By automating the entire auction lifecycle—from creation to bidding and settlement—Gavl ensures fairness, immutability, and financial security without relying on intermediaries.

## Key Features

* **Auction Creation:** Sellers can list digital assets with detailed descriptions, set starting prices, and define auction durations.
* **Live Bidding:** Participants can place competitive bids that must exceed the current highest bid by a defined increment.
* **Automatic Escrow:** Bid amounts are securely held in contract escrow, ensuring funds are locked until the auction ends or a bidder is outbid.
* **Outbid Refunds:** Previous highest bidders automatically receive refunds when outbid, maintaining transparent fund flow.
* **Fair Settlement:** Sellers can claim proceeds after auction closure, and highest bidders can claim items once confirmed.
* **Immutable Records:** Every bid and auction detail is permanently recorded on-chain for auditability.

## Core Components

1. **Error Constants:** Predefined error codes manage invalid operations such as unauthorized access, invalid bids, and ended auctions.
2. **State Variables:**

   * `auction-counter` tracks the total number of auctions created.
3. **Data Maps:**

   * `auctions`: Stores auction metadata, including seller, item details, prices, and current status.
   * `bids`: Keeps each bidder’s most recent bid details and status (e.g., outbid or active).
   * `bid-history`: Maintains the full chronological record of all bids per auction.
   * `escrow-balances`: Records funds held temporarily for each bidder during active auctions.
4. **Core Functions:**

   * `create-auction`: Allows users to list new assets for auction with customizable parameters.
   * `place-bid`: Enables users to place valid bids, transfer funds into escrow, and handle outbid refunds.

## Smart Contract Flow

1. **Listing:** The seller initializes an auction by providing asset details, a starting price, and a duration.
2. **Bidding:** Participants place bids above the current highest offer. Each new bid replaces the prior highest, which is refunded automatically.
3. **Closing:** When the auction duration elapses, bidding ends, and ownership transfer or payout functions (to be defined) can be executed.

## Governance and Security

* All transactions are governed by Clarity’s predictable execution model, ensuring no hidden logic or reentrancy risks.
* Only the contract logic dictates ownership and fund movements, removing any need for centralized control.

## Future Extensions

* Automated settlement for sellers and buyers upon auction completion.
* Fee collection for platform sustainability.
* Support for NFT integration and cross-contract interoperability.

**Gavl** embodies decentralized integrity, empowering creators and collectors to transact transparently in a fully autonomous digital marketplace.
