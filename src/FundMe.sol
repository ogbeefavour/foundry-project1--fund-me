// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {PriceConverter} from "./PriceConverter library.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

contract FundMe{
    uint256 public constant MINIMUM_USD = 5e10;
    address[] public s_funders;
    mapping(address Sender => uint256 amountFunded) public s_addressToAmountFunded;
    using PriceConverter for uint256;
    address private immutable i_owner;
    AggregatorV3Interface private s_priceFeed;
    constructor(address priceFeedAddress) {
        i_owner = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeedAddress);

        
    }
    function fund() public payable{
        require(msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD, "Not Enough ETH!");
        s_funders.push(msg.sender);
          s_addressToAmountFunded[msg.sender] += msg.value;
    }
    function withdraw() OnlyOwners public {
            uint256 fundersCount = s_funders.length;
        for(uint256 funderIndex = 0; funderIndex < fundersCount; funderIndex++){
           address Sender = s_funders[funderIndex];
           s_addressToAmountFunded[Sender] = 0;
        }
      (bool callSuccess,) = payable(msg.sender).call{value :address(this).balance}("");
      require(callSuccess, "call failed");        
    }
      function getVersion() public view returns(uint256) {
        return s_priceFeed.version();

    }

    
    modifier OnlyOwners(){
        require(msg.sender == i_owner, "Not Owner");
        _;
    }

    fallback() external payable {
      fund();
    }

    receive() external payable {
      fund();
    }

    function getAddressToAmountFunded(address fundingAddress) external view returns(uint256) {
      return s_addressToAmountFunded[fundingAddress];
    }

    function getFunder(uint index) external view returns(address) {
      return s_funders[index];
    }

    function getOwner() external view returns(address) {
      return i_owner;
    }
}