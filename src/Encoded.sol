// SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;


//* cuando enviamos un contrato a la cadena enviamos enviamos contract.bin (binaria)
//* transactions fields
    //* Nonce: contador para el account.
    //* gas price: precio por unidad del gas.
    //* Gas limit: maximo de gas que puede usar la transaction.
    //* to: Address para quien va la transaction. - cuando es un smart contract esto es null
    //* value: Amount en wei para enviar.
    //* Data: data que se quiere enviar al destinatario. - cuando es un smart contract se envia init code , contract byte code
    //* chainId: blockhain id 
    //* v,r,s: components de la transaction signature.

    //* ABI: application binari interface: codificar hasta llegar a binarios

    //* abi.encodePacked es una especie de codificacion enpaquetada como un compressor, 
    //* ahorra gas cuando codifica strings empaquetadas 
    //* abi.encodePacked

contract Encoding {
    
    // devuelve un objeto de bytes y lo wrapping en un string
    function combineStrings() public pure returns (string memory) {
        return string(abi.encodePacked("Hi Mom", "Miss you")); // empaqueta mediante la abi combinando dos strings juntandolos
    }

    function concatStrings() public pure returns (string memory) {
        return string.concat("Hi Mom", "Miss you"); 
    }

    //* Cuando enviamos una transacción, esta se compila a bytecode y se envía en un objeto de datos de la transacción.
    //* Ese objeto de datos ahora regula cómo interactuarán con él las futuras transacciones.
    //* Por ejemplo: https://etherscan.io/tx/0x112133a0a74af775234c077c397c8b75850ceb61840b33b23ae06b753da40490

    //* los bytecodes representan las intrucciones de computadora de bajo nivel para hacer nuestro contrato
    //* codigos de operacion


    //* codifica este numero hasta su version binaria
    function encodeNumber() public pure returns (bytes memory) {
        return abi.encode(1);
    }//* 0x0000000000000000000000000000000000000000000000000000000000000001 hexadecimal

    function encodeSring() public pure returns (bytes memory) {
        return abi.encode("Hi Mom");
    }//* 0x000000000000000000000000000000000000000000000000000000000000002000000000000000000000000000000000000000000000000000000000000000064869204d6f6d0000000000000000000000000000000000000000000000000000 hexadecimal

    function encodeSringPacked() public pure returns (bytes memory) {
        return abi.encodePacked("Hi Mom");
    } //* 0x4869204d6f6d mucho mas pequeño

    function encodeSringBytes() public pure returns (bytes memory) {
        return bytes("Hi Mom");
    } //* 0x4869204d6f6d mucho mas pequeño

    function decodeString() public pure returns (string memory) {
        bytes memory dataEncode = encodeSring();
        string memory someString = abi.decode(dataEncode, (string));
        return someString;
    } //* Hi Mom


    function multiEncode() public pure returns (bytes memory) {
        bytes memory encoded = abi.encode("Hi Mom", "Miss you");
        return encoded;
    }

    function multiDecoded() public pure returns (string memory, string memory) {
        (string memory firtsString, string memory secondString) = abi.decode(multiEncode(), (string, string));
        return  (firtsString, secondString);
    }

    function multiEncodePacked() public pure returns (bytes memory) {
        return abi.encodePacked("Hi Mom", "Miss you");
    }

    function multiDecodePacked() public pure returns (string memory) {
        return string(multiEncodePacked());
    }

    //* RECUERDA que se nesecita el ABI y el Contract Address para llamar o enviar una fuction 
    //* como enviamos transacciones que llaman a funcions solo con el campo de datos populated?
    //* como llenamos el campo de datos para realizar una de estas llamadas a functions?

    //* Solidity tiene palabras clave de bajo nivel, como "staticcall" y "call". Ya hemos usado "call" antes, 
    //* pero no hemos explicado bien qué sucedía. También existe "send"... pero olvídense de "send". 

    //* low-level keyword
    //* "call": Cómo llamamos a funciones para cambiar el estado de la blockchain.
    //* "staticcall: Así es como (a bajo nivel) realizamos nuestras llamadas a funciones de "view" o "pure", y potencialmente no cambiamos el estado de la blockchain.

    //* "Cuando llamas a una función, estás llamando a "call" en secreto, con todo compilado a los binarios para ti. Un recuerdo de cuando retiramos ETH de nuestro sorteo:

    function withdraw(address recentWinner) public {
        (bool success, ) = recentWinner.call{value: address(this).balance}("");
        require(success, "Transfer Failed");
    }


    //* ¿Recuerdas esto?
    //* - En nuestro {} pudimos pasar campos específicos de una transacción, como value.
    //* - En nuestro () pudimos pasar datos para llamar a una función específica, ¡pero no había ninguna función que quisiéramos llamar!
    //* Solo enviamos ETH, ¡así que no necesitábamos llamar a ninguna función!
    //* Si queremos llamar a una función o enviar datos, lo haremos entre paréntesis.
} 