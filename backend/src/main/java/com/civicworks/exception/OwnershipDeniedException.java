package com.civicworks.exception;

public class OwnershipDeniedException extends RuntimeException {

    public OwnershipDeniedException(String message) {
        super(message);
    }
}
