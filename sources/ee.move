module ee::nft {
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use std::string::{Self, String};
    use sui::url::{Self, Url};
    use sui::event;
    use sui::display;
    use sui::package;

    /// One-time witness for creating Display object
    public struct NFT has drop {}

    /// NFT struct representing a unique digital asset
    public struct SimpleNFT has key, store {
        id: UID,
        name: String,
        description: String,
        url: Url,
        creator: address,
    }

    /// Event emitted when a new NFT is minted
    public struct NFTMinted has copy, drop {
        object_id: address,
        creator: address,
        name: String,
    }

    /// Create a new NFT
    public entry fun mint_nft(
        name: vector<u8>,
        description: vector<u8>,
        url: vector<u8>,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        
        let nft = SimpleNFT {
            id: object::new(ctx),
            name: string::utf8(name),
            description: string::utf8(description),
            url: url::new_unsafe_from_bytes(url),
            creator: sender,
        };

        let nft_id = object::id_address(&nft);
        
        // Emit minting event
        event::emit(NFTMinted {
            object_id: nft_id,
            creator: sender,
            name: nft.name,
        });

        // Transfer NFT to the creator
        transfer::public_transfer(nft, sender);
    }

    /// Transfer NFT to another address
    public entry fun transfer_nft(
        nft: SimpleNFT, 
        recipient: address
    ) {
        transfer::public_transfer(nft, recipient);
    }

    /// Get NFT details (view function)
    public fun get_nft_info(nft: &SimpleNFT): (String, String, Url, address) {
        (nft.name, nft.description, nft.url, nft.creator)
    }

    /// Burn (destroy) an NFT
    public entry fun burn_nft(nft: SimpleNFT) {
        let SimpleNFT { id, name: _, description: _, url: _, creator: _ } = nft;
        object::delete(id);
    }

    /// Create and configure Display object for NFTs
    fun init(otw: NFT, ctx: &mut TxContext) {
        let keys = vector[
            string::utf8(b"name"),
            string::utf8(b"description"),
            string::utf8(b"image_url"),
            string::utf8(b"creator"),
        ];

        let values = vector[
            string::utf8(b"{name}"),
            string::utf8(b"{description}"),
            string::utf8(b"{url}"),
            string::utf8(b"{creator}"),
        ];

        let publisher = package::claim(otw, ctx);
        let mut display = display::new_with_fields<SimpleNFT>(
            &publisher, keys, values, ctx
        );
        display::update_version(&mut display);

        transfer::public_transfer(publisher, tx_context::sender(ctx));
        transfer::public_transfer(display, tx_context::sender(ctx));
    }
}