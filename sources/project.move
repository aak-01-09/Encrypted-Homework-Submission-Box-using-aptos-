module MyModule::HomeworkSubmission {
    use aptos_framework::signer;
    use std::vector;
    use std::string::{Self, String};

    /// Error codes
    const E_NOT_TEACHER: u64 = 1;
    const E_SUBMISSION_NOT_FOUND: u64 = 2;
    const E_NOT_AUTHORIZED: u64 = 3;

    /// Struct representing a homework submission
    struct HomeworkSubmission has store, key {
        submissions: vector<Submission>,
        teacher_address: address,
    }

    /// Individual submission entry
    struct Submission has store, drop, copy {
        student_address: address,
        encrypted_content: String,
        assignment_id: String,
        timestamp: u64,
    }

    /// Function to initialize the homework submission box (teacher only)
    public fun initialize_submission_box(teacher: &signer) {
        let teacher_addr = signer::address_of(teacher);
        let submission_box = HomeworkSubmission {
            submissions: vector::empty<Submission>(),
            teacher_address: teacher_addr,
        };
        move_to(teacher, submission_box);
    }

    /// Function to submit encrypted homework (students)
    public fun submit_homework(
        student: &signer,
        teacher_address: address,
        encrypted_content: String,
        assignment_id: String,
        timestamp: u64
    ) acquires HomeworkSubmission {
        let student_addr = signer::address_of(student);
        let submission_box = borrow_global_mut<HomeworkSubmission>(teacher_address);
        
        let new_submission = Submission {
            student_address: student_addr,
            encrypted_content,
            assignment_id,
            timestamp,
        };
        
        vector::push_back(&mut submission_box.submissions, new_submission);
    }

    /// View function for teacher to access all submissions
    #[view]
    public fun view_submissions(teacher_address: address): vector<Submission> acquires HomeworkSubmission {
        let submission_box = borrow_global<HomeworkSubmission>(teacher_address);
        submission_box.submissions
    }
}