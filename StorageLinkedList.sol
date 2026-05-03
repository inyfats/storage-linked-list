// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title StorageLinkedList
/// @notice Maintains an ascending ordered linked list of addresses in contract storage.
/// @dev Addresses are ordered by their numeric value. The zero address is the end sentinel.
interface IStorageLinkedList {
    /// @notice Emitted when an address is inserted.
    event Inserted(address indexed account, address indexed previous, address indexed next);

    /// @notice Inserts one address while keeping ascending order.
    function insert(address account) external returns (bool);

    /// @notice Returns the successor of an inserted address.
    function next(address account) external view returns (address);

    /// @notice Returns the smallest address in the list, or zero when empty.
    function head() external view returns (address);

    /// @notice Returns the largest address in the list, or zero when empty.
    function tail() external view returns (address);

    /// @notice Returns true when the address is currently in the list.
    function contains(address account) external view returns (bool);

    /// @notice Returns the number of stored addresses.
    function length() external view returns (uint256);
}

/// @title StorageLinkedList
/// @notice Learning-sized ordered linked list for EVM addresses.
/// @dev Uses mappings for links and membership. Insert is O(n) in the worst case.
contract StorageLinkedList is IStorageLinkedList {
    /// @notice Current administrator.
    address public owner;

    /// @notice When true, insert and insertMany revert.
    bool public paused;

    /// @notice Maximum number of addresses accepted by insertMany.
    uint256 public maxBatchSize;

    /// @notice Number of addresses currently stored.
    uint256 private _length;

    /// @notice Smallest stored address, or zero when the list is empty.
    address private _head;

    /// @notice Largest stored address, or zero when the list is empty.
    address private _tail;

    /// @dev Maps an address to its successor.
    mapping(address => address) private _next;

    /// @dev Tracks membership so duplicates and missing lookups are explicit.
    mapping(address => bool) private _member;

    /// @notice Emitted when ownership changes.
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /// @notice Emitted when the paused flag changes.
    event PausedSet(bool indexed paused);

    /// @notice Emitted when the batch limit changes.
    event MaxBatchSizeSet(uint256 previousSize, uint256 newSize);

    error NotOwner();
    error ContractPaused();
    error ZeroAddress();
    error AlreadyInserted(address account);
    error NotInserted(address account);
    error BatchTooLarge(uint256 provided, uint256 maximum);
    error EmptyBatch();
    error InvalidMaxBatch();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier whenActive() {
        if (paused) revert ContractPaused();
        _;
    }

    constructor() {
        owner = msg.sender;
        maxBatchSize = 50;
        emit OwnershipTransferred(address(0), msg.sender);
    }

    /// @inheritdoc IStorageLinkedList
    function insert(address account) external override whenActive returns (bool) {
        _insert(account);
        return true;
    }

    /// @notice Inserts several addresses in one transaction.
    /// @param accounts Addresses to insert. Duplicates and zero addresses revert.
    /// @return insertedCount Number of addresses inserted.
    function insertMany(address[] calldata accounts) external whenActive returns (uint256 insertedCount) {
        uint256 count = accounts.length;
        if (count == 0) revert EmptyBatch();
        if (count > maxBatchSize) revert BatchTooLarge(count, maxBatchSize);
        for (uint256 i = 0; i < count; i++) {
            _insert(accounts[i]);
            insertedCount++;
        }
    }

    /// @inheritdoc IStorageLinkedList
    function next(address account) external view override returns (address) {
        if (!_member[account]) revert NotInserted(account);
        return _next[account];
    }

    /// @inheritdoc IStorageLinkedList
    function head() external view override returns (address) {
        return _head;
    }

    /// @inheritdoc IStorageLinkedList
    function tail() external view override returns (address) {
        return _tail;
    }

    /// @inheritdoc IStorageLinkedList
    function contains(address account) external view override returns (bool) {
        return _member[account];
    }

    /// @inheritdoc IStorageLinkedList
    function length() external view override returns (uint256) {
        return _length;
    }

    /// @notice Returns every address in ascending order.
    /// @dev Intended for small lists and off-chain reads; this copies the list into memory.
    function all() external view returns (address[] memory accounts) {
        accounts = new address[](_length);
        address cursor = _head;
        uint256 index = 0;
        while (cursor != address(0)) {
            accounts[index] = cursor;
            cursor = _next[cursor];
            index++;
        }
    }

    /// @notice Pauses or resumes insert operations.
    function setPaused(bool newPaused) external onlyOwner {
        paused = newPaused;
        emit PausedSet(newPaused);
    }

    /// @notice Changes the maximum batch size used by insertMany.
    function setMaxBatchSize(uint256 newSize) external onlyOwner {
        if (newSize == 0) revert InvalidMaxBatch();
        uint256 oldSize = maxBatchSize;
        maxBatchSize = newSize;
        emit MaxBatchSizeSet(oldSize, newSize);
    }

    /// @notice Transfers administrator rights to a new address.
    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        address previousOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(previousOwner, newOwner);
    }

    /// @dev Inserts an address into the sorted list.
    function _insert(address account) private {
        if (account == address(0)) revert ZeroAddress();
        if (_member[account]) revert AlreadyInserted(account);

        _member[account] = true;
        _length++;

        if (_head == address(0)) {
            _head = account;
            _tail = account;
            emit Inserted(account, address(0), address(0));
            return;
        }

        if (account < _head) {
            _next[account] = _head;
            _head = account;
            emit Inserted(account, address(0), _next[account]);
            return;
        }

        address previous = _head;
        address current = _next[previous];
        while (current != address(0) && current < account) {
            previous = current;
            current = _next[current];
        }

        _next[previous] = account;
        _next[account] = current;
        if (current == address(0)) {
            _tail = account;
        }
        emit Inserted(account, previous, current);
    }
}
