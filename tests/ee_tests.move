#[test_only]
module ee::nft_tests {
    use ee::nft::{Self, SimpleNFT};
    use sui::test_scenario;
    use std::string;

    #[test]
    fun test_mint_nft() {
        let mut scenario = test_scenario::begin(@0x1);
        
        // Mint NFT
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            nft::mint_nft(
                b"Test NFT",
                b"A test NFT for unit testing",
                b"https://example.com/nft.png",
                test_scenario::ctx(&mut scenario)
            );
        };
        
        // Check that NFT was created and transferred to sender
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            assert!(test_scenario::has_most_recent_for_sender<SimpleNFT>(&scenario), 0);
            let nft_obj = test_scenario::take_from_sender<SimpleNFT>(&scenario);
            
            let (name, desc, _, creator) = nft::get_nft_info(&nft_obj);
            assert!(name == string::utf8(b"Test NFT"), 1);
            assert!(desc == string::utf8(b"A test NFT for unit testing"), 2);
            assert!(creator == @0x1, 3);
            
            test_scenario::return_to_sender(&scenario, nft_obj);
        };
        
        test_scenario::end(scenario);
    }

    #[test]
    fun test_transfer_nft() {
        let mut scenario = test_scenario::begin(@0x1);
        
        // Mint NFT
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            nft::mint_nft(
                b"Transfer Test",
                b"NFT for transfer testing",
                b"https://example.com/transfer.png",
                test_scenario::ctx(&mut scenario)
            );
        };
        
        // Transfer NFT to another address
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let nft_obj = test_scenario::take_from_sender<SimpleNFT>(&scenario);
            nft::transfer_nft(nft_obj, @0x2);
        };
        
        // Verify NFT was transferred
        test_scenario::next_tx(&mut scenario, @0x2);
        {
            assert!(test_scenario::has_most_recent_for_sender<SimpleNFT>(&scenario), 0);
        };
        
        test_scenario::end(scenario);
    }

    #[test]
    fun test_burn_nft() {
        let mut scenario = test_scenario::begin(@0x1);
        
        // Mint NFT
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            nft::mint_nft(
                b"Burn Test",
                b"NFT to be burned",
                b"https://example.com/burn.png",
                test_scenario::ctx(&mut scenario)
            );
        };
        
        // Burn NFT
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let nft_obj = test_scenario::take_from_sender<SimpleNFT>(&scenario);
            nft::burn_nft(nft_obj);
        };
        
        // Verify NFT was burned
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            assert!(!test_scenario::has_most_recent_for_sender<SimpleNFT>(&scenario), 0);
        };
        
        test_scenario::end(scenario);
    }
}
