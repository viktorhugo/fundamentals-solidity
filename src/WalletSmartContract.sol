// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract SmartContractWallet {

    address payable public owner;
    address payable public  nextOwner;
    uint guardiansResetCount;
    uint public constant CONFIRMATIONS_FROM_GUARDIANS_RESET = 3;

    mapping(address => uint) public allowance;
    mapping(address => bool) public isAllowedToSend;
    mapping(address => bool) public guardians;
    mapping(address => mapping(address => bool)) public nextOwnerGuardianVotes;

    constructor() {
        owner = payable(msg.sender);
    }

    // realiza la función de recibir Ether, sin ningun tipo de interaccion con la variable owner
    receive() external payable {} 

    function setGuardian(address _guardian, bool _isGuardian) public {
        require(msg.sender == owner, "Only the owner can add guardians, aborting");
        guardians[_guardian]= _isGuardian;
    }

    function proposeNewOwner(address payable _newOwner) public {
        require(guardians[msg.sender], "Only guardians can set the new owner, aborting");
        require(nextOwnerGuardianVotes[_newOwner][msg.sender] == false, "Guardian already voted");

        if (_newOwner != nextOwner) {
            nextOwner = _newOwner;
            guardiansResetCount = 0; // reinicia el contador de confirmaciones
        } else {
            guardiansResetCount++;
        }

        if (guardiansResetCount >= CONFIRMATIONS_FROM_GUARDIANS_RESET) {
            owner = nextOwner;
            nextOwner = payable(address(0)); // resetea el nextOwner
        }
        
    }

    function setAllowance(address _for, uint _amount) public {
        require(msg.sender == owner, "Only the owner can set allowance, aborting");
        allowance[_for] = _amount;

        if (_amount > 0) {
            isAllowedToSend[_for] = true; // permite que la dirección pueda enviar fondos
        } else {
            isAllowedToSend[_for] = false; // revoca el permiso si la cantidad es cero
        }
    }

    // Nesecitamos poder interactuar con otros smart contracts    
    function transfer(address payable _to, uint256 _amount, bytes memory _payload) public returns (bytes memory) {
        // require(msg.sender == owner, "Only the owner can transfer funds");
        if (msg.sender != owner) {
            require(allowance[msg.sender] >= _amount,  "You are trying to send more than you are  allowed to, Aborting transfer");
            require(isAllowedToSend[msg.sender], "You are not allowed to send anything from this smart contract");

            allowance[msg.sender] -= _amount; // reduce the allowance
        }

        (bool success, bytes memory returnData ) = _to.call{value: _amount}(_payload);
        require(success, "Transfer failed");
        return returnData; // devuelve los datos de retorno del contrato llamado
    }


}