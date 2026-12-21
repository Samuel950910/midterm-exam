! 使用 Numerical Recipes 官方 gaussj 副程式求 4x4 矩陣的反矩陣，並做驗算
!
! 【來源說明】
!   gaussj：W. H. Press, S. A. Teukolsky, W. T. Vetterling, B. P. Flannery,
!     Numerical Recipes in Fortran 77: The Art of Scientific Computing, 2nd ed.,
!     Cambridge University Press, 1992, §2.1 Gauss-Jordan Elimination。
!     檔案 gaussj.f 由學生提供（檔尾標示 (C) Copr. 1986-92 Numerical Recipes Software），
!     原封不動使用；依 Numerical Recipes 授權規定不公開散布，所以不放進 GitHub 與網站。
!   本主程式（gaussj_nr_main.f90）由 AI 撰寫，只負責準備資料、呼叫 gaussj、印出結果與驗算。
!
! 編譯：gfortran -Wall -Wextra -c gaussj.f
!       gfortran -Wall -Wextra -o gaussj_nr gaussj_nr_main.f90 gaussj.o
! 執行：./gaussj_nr
program gaussj_nr_main
  implicit none
  ! 官方 gaussj 的呼叫介面（原樣照抄參數型態：單精度 REAL）
  interface
    subroutine gaussj(a, n, np, b, m, mp)
      integer :: n, np, m, mp
      real :: a(np, np), b(np, mp)
    end subroutine gaussj
  end interface
  integer, parameter :: n = 4, np = 4    ! n：實際大小；np：陣列宣告的實體大小
  integer, parameter :: m = 1, mp = 1    ! m：右邊向量的個數；mp：b 宣告的實體行數
  real :: a0(np, np), a(np, np), b(np, mp), xtrue(n), eye(n, n), prod(n, n), r(n)
  integer :: i

  ! 與自行撰寫版本相同的矩陣（逐列寫出，reshape 是依行填，所以要轉置）
  a0 = transpose(reshape([ 2.,  1.,  8., -5., &
                           3.,  6., -4.,  2., &
                           4., -2.,  1.,  3., &
                           1., -3.,  2.,  7.], [4, 4]))
  xtrue = [1., 2., 3., 4.]
  b(:, 1) = matmul(a0, xtrue)            ! b = A * (1,2,3,4)，所以 Ax = b 的正確答案是 (1,2,3,4)

  call print_matrix('矩陣 A', a0)
  write(*,'(A,4F10.4)') '右邊向量 b = A*(1,2,3,4) = ', b(:, 1)

  a = a0
  call gaussj(a, n, np, b, m, mp)        ! 官方介面：a 換成 A^-1，b 換成解 x

  call print_matrix('反矩陣 A^-1（NR 官方 gaussj 結果）', a)

  eye = 0.
  do i = 1, n
    eye(i, i) = 1.
  end do

  write(*,'(/A)') '===== 驗算（單精度 REAL）====='
  prod = matmul(a0, a)
  call print_matrix('A * A^-1（應為單位矩陣 I）', prod)
  write(*,'(A,ES10.2)') '  max |A*A^-1 - I| = ', maxval(abs(prod - eye))
  prod = matmul(a, a0)
  call print_matrix('A^-1 * A（應為單位矩陣 I）', prod)
  write(*,'(A,ES10.2)') '  max |A^-1*A - I| = ', maxval(abs(prod - eye))

  write(*,'(/A,4F12.8)') 'gaussj 解出的 x   = ', b(:, 1)
  write(*,'(A,4F12.8)')  '正確答案 x        = ', xtrue
  write(*,'(A,ES10.2)')  '  max |x - 正確答案| = ', maxval(abs(b(:, 1) - xtrue))
  r = matmul(a0, b(:, 1)) - matmul(a0, xtrue)
  write(*,'(A,ES10.2)')  '  max |A*x - b|     = ', maxval(abs(r))
  write(*,'(A,ES10.2)')  '單精度機器精度 epsilon(1.0) = ', epsilon(1.)

contains

  subroutine print_matrix(title, x)
    character(len=*), intent(in) :: title
    real, intent(in) :: x(:, :)
    integer :: k
    write(*,'(/A)') title
    do k = 1, size(x, 1)
      write(*,'(4F14.8)') x(k, :)
    end do
  end subroutine print_matrix

end program gaussj_nr_main
