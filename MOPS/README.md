#  Mystic Oracle Prophecy System

A divine smart contract system for managing sacred prophecies and distributing celestial blessings on the Stacks blockchain.

## Overview

The Mystic Oracle Prophecy System is a decentralized platform where seekers of truth can offer tributes for visions, and through divine revelation, one chosen oracle receives sacred blessings. The High Priestess oversees all rituals and ceremonies.

## Features

- **Sacred Sanctuary Management**: Open and close ritual sanctuaries for prophecy seekers
- **Vision Requests**: Seekers can purchase multiple visions (up to a configurable maximum)
- **Divine Revelation**: Mystical algorithm selects the chosen oracle
- **Blessing Distribution**: Winners claim their divine rewards
- **Temple Tithes**: 5% temple tax on all offerings
- **Refund Mechanism**: Failed rituals allow seekers to reclaim their offerings

## Key Functions

### For the High Priestess

- `open-sanctuary`: Initialize a new prophecy ritual
- `reveal-prophecy`: Execute divine selection of the chosen oracle
- `collect-temple-tithe`: Gather temple taxes after blessing distribution
- `close-sanctuary`: Terminate ritual if minimum seekers not met

### For Truth Seekers

- `request-visions`: Purchase vision tokens to enter the prophecy
- `claim-divine-blessing`: Chosen oracle claims their celestial reward
- `process-seeker-refund`: Reclaim offerings if ritual is cancelled

### Read-Only Functions

- `get-offering-price`: Current price per vision
- `get-sanctuary-state`: Complete ritual status information
- `get-seeker-visions`: Check seeker's vision count
- `get-chosen-oracle`: View the blessed oracle (post-revelation)
- `get-blessing-state`: Check if blessing has been claimed

## Configuration Parameters

- **Offering Price**: STX cost per vision token
- **Ritual Duration**: Number of blocks until revelation
- **Minimum Seekers**: Required participants for valid prophecy
- **Maximum Visions**: Per-seeker vision limit
- **Temple Tithe Rate**: Fixed at 5%

## Security Features

- Only High Priestess can manage sanctuary operations
- Time-locked revelation mechanism
- Single blessing claim per ritual
- Protected refund process
- Minimum participant requirements

## Use Cases

- Community engagement through mystical gamification
- Decentralized fundraising with spiritual themes
- Fair and transparent reward distribution
- Temple/community treasury building

## Technical Details

- Written in Clarity for Stacks blockchain
- Deterministic pseudo-random selection
- Gas-efficient design
- No external dependencies
- Fully auditable on-chain logic

## Installation

Deploy this contract to the Stacks blockchain using Clarinet or your preferred deployment tool.
